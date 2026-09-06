import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/flight_result_models.dart';
import '../api/flight_result_api_service.dart';
import 'global_state_service.dart';
import 'flight_search_state_service.dart';

enum SortType {
  cheapest,
  shortest,
  experience,
  departureEarliest,
  departureLatest,
}

class FlightFilters {
  double minPrice = 0;
  double maxPrice = 0;
  List<int> allowedStops = [0, 1, 2]; // 0, 1, 2+
  List<String> allowedAirlines = [];
  bool? isRefundable; // null = all, true = only, false = non
  double maxDuration = 0;
  
  // Time ranges in minutes (0 to 1440)
  double minOutboundDept = 0;
  double maxOutboundDept = 1440;
  double minOutboundArr = 0;
  double maxOutboundArr = 1440;
  double minReturnDept = 0;
  double maxReturnDept = 1440;
  double minReturnArr = 0;
  double maxReturnArr = 1440;

  bool sameAirline = false;
  bool overnight = false;
  bool longStops = false;

  void reset(double minP, double maxP, double maxD, List<String> airlines) {
    minPrice = minP;
    maxPrice = maxP;
    maxDuration = maxD;
    allowedStops = [0, 1, 2];
    allowedAirlines = List.from(airlines);
    isRefundable = null;
    minOutboundDept = 0;
    maxOutboundDept = 1440;
    minOutboundArr = 0;
    maxOutboundArr = 1440;
    minReturnDept = 0;
    maxReturnDept = 1440;
    minReturnArr = 0;
    maxReturnArr = 1440;
    sameAirline = false;
    overnight = false;
    longStops = false;
  }
}

class FlightResultStateService extends ChangeNotifier {
  final FlightResultApiService _apiService;
  final FlightSearchStateService _searchState;
  final GlobalStateService _globalState;

  FlightSearchResult? _response;
  List<AirItinerary> _allItineraries = [];
  List<AirItinerary> _filteredItineraries = [];

  bool _isLoading = false;
  String _error = '';
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  // Branded Fares & Fare Rules
  FlightSearchResponse? _brandedFareResponse;
  FareRulesResponse? _fareRulesResponse;
  bool _isBrandedFaresLoading = false;
  bool _isFareRulesLoading = false;

  // Filtering & Sorting
  SortType _currentSort = SortType.cheapest;
  final FlightFilters _filters = FlightFilters();
  
  // Available filter options extracted from results
  double _absMinPrice = 0;
  double _absMaxPrice = 0;
  double _absMaxDuration = 0;
  List<String> _availableAirlines = [];
  Map<String, String> _airlineNames = {};

  bool get isLoading => _isLoading;
  String get error => _error;
  List<AirItinerary> get filteredItineraries => _filteredItineraries;
  FlightSearchResult? get response => _response;
  SortType get currentSort => _currentSort;
  FlightFilters get filters => _filters;

  double get absMinPrice => _absMinPrice;
  double get absMaxPrice => _absMaxPrice;
  double get absMaxDuration => _absMaxDuration;
  List<String> get availableAirlines => _availableAirlines;
  Map<String, String> get airlineNames => _airlineNames;

  FlightSearchResponse? get brandedFareResponse => _brandedFareResponse;
  FareRulesResponse? get fareRulesResponse => _fareRulesResponse;
  bool get isBrandedFaresLoading => _isBrandedFaresLoading;
  bool get isFareRulesLoading => _isFareRulesLoading;

  FlightResultStateService(
    this._apiService,
    this._searchState,
    this._globalState,
  );

  Future<void> loadFlights() async {
    _isLoading = true;
    _error = '';
    _allItineraries = [];
    _filteredItineraries = [];
    notifyListeners();

    try {
      final dateFormatter = DateFormat('MMMM dd, y', 'en');
      final List<String> legs = [];

      for (final seg in _searchState.segments) {
        final depDate = seg.departureDate != null ? dateFormatter.format(seg.departureDate!) : '';
        legs.add('${seg.origin?.code}-${seg.destination?.code}-$depDate');
      }

      if (_searchState.tripType == TripType.roundTrip && _searchState.returnDate != null) {
        final retDate = dateFormatter.format(_searchState.returnDate!);
        final origin = _searchState.segments[0].origin?.code ?? '';
        final dest = _searchState.segments[0].destination?.code ?? '';
        legs.add('$dest-$origin-$retDate');
      }

      final flightsInfo = legs.join('_');
      final passengers = 'A-${_searchState.passengers.adults}-C-${_searchState.passengers.children}-I-${_searchState.passengers.infants}';
      
      final now = DateTime.now();
      String r() => (now.millisecondsSinceEpoch % 10).toString();
      final searchId = '${now.year}B${now.month}I${now.weekday}S${now.millisecond}H${r()}0B${r()}0I${r()}0S${r()}0H${r()}0I${r()}0';

      final searchReq = SearchFlightModule(
        lan: _globalState.currentLanguage,
        currency: _globalState.currentCurrency?.currencyCode ?? 'KWD',
        pointOfReservation: _globalState.pos?.country ?? 'EG',
        flightType: _searchState.tripType == TripType.oneWay ? 'OneWay' : _searchState.tripType == TripType.roundTrip ? 'RoundTrip' : 'MultiCity',
        flightsInfo: flightsInfo,
        passengers: passengers,
        cClass: _searchState.cabinClass.name,
        searchId: searchId,
        showDirect: false,
        preferredAirLine: 'all',
        destinationType: 'Airport_Airport',
      );

      _response = await _apiService.searchFlight(searchReq);

      if (_response != null) {
        // If initial search API already returned flight itineraries, bind data immediately and return
        if (_response!.airItineraries.isNotEmpty) {
          _allItineraries = _response!.airItineraries.map((itinerary) {
            return (itinerary.searchCriteria == null)
                ? itinerary.copyWith(searchCriteria: _response!.searchCriteria)
                : itinerary;
          }).toList();

          _extractFilterBounds();
          _filters.reset(_absMinPrice, _absMaxPrice, _absMaxDuration, _availableAirlines);
          applyFilters();
          _isLoading = false;
          notifyListeners();
          return;
        }

        // Fallback polling only if initial response has no itineraries
        final initialSearchId = _response!.searchCriteria?.searchId.isNotEmpty == true
            ? _response!.searchCriteria!.searchId
            : searchReq.searchId;

        bool dataLoaded = false;
        String currentSearchId = initialSearchId;

        for (int attempt = 1; attempt <= 30; attempt++) {
          if (_isDisposed) break;

          await Future.delayed(const Duration(seconds: 1));
          if (_isDisposed) break;

          try {
            final pollRes = await _apiService.getFlightsResults(currentSearchId);
            if (pollRes == null) continue;

            if (pollRes.searchId.isNotEmpty) {
              currentSearchId = pollRes.searchId;
            }

            final pollResult = pollRes.airItineraryListDTO;
            if (pollResult != null && pollResult.airItineraries.isNotEmpty) {
              final mergedResult = FlightSearchResult(
                status: pollResult.status.isNotEmpty ? pollResult.status : _response!.status,
                searchResultException: pollResult.searchResultException ?? _response!.searchResultException,
                airlines: pollResult.airlines.isNotEmpty ? pollResult.airlines : _response!.airlines,
                airItineraries: pollResult.airItineraries,
                searchCriteria: pollResult.searchCriteria ?? _response!.searchCriteria,
                cabinClasses: pollResult.cabinClasses.isNotEmpty ? pollResult.cabinClasses : _response!.cabinClasses,
              );

              _response = mergedResult;
              _allItineraries = mergedResult.airItineraries.map((itinerary) {
                return (itinerary.searchCriteria == null)
                    ? itinerary.copyWith(searchCriteria: mergedResult.searchCriteria)
                    : itinerary;
              }).toList();

              _extractFilterBounds();
              _filters.reset(_absMinPrice, _absMaxPrice, _absMaxDuration, _availableAirlines);
              applyFilters();

              if (!dataLoaded) {
                dataLoaded = true;
                _isLoading = false;
                notifyListeners();
              }
            }

            if (pollRes.isCompleted) {
              break;
            }
          } catch (e) {
            debugPrint('❌ Error in poll iteration $attempt: $e');
          }
        }

        if (!dataLoaded && !_isDisposed) {
          _error = _response?.status == 'Valid' ? 'No flights found for this route.' : 'Search returned an error: ${_response?.status ?? "Unknown"}';
        }
      } else {
        _error = 'Initial search request failed.';
      }
    } catch (e) {
      _error = 'Failed to fetch flights: $e';
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }


  void _extractFilterBounds() {
    if (_allItineraries.isEmpty) return;

    _absMinPrice = _allItineraries.first.itinTotalFare.amount.toDouble();
    _absMaxPrice = _allItineraries.first.itinTotalFare.amount.toDouble();
    _absMaxDuration = _allItineraries.first.totalDuration.toDouble();
    _availableAirlines = [];
    _airlineNames = {};

    for (var itin in _allItineraries) {
      if (itin.itinTotalFare.amount < _absMinPrice) _absMinPrice = itin.itinTotalFare.amount.toDouble();
      if (itin.itinTotalFare.amount > _absMaxPrice) _absMaxPrice = itin.itinTotalFare.amount.toDouble();
      if (itin.totalDuration > _absMaxDuration) _absMaxDuration = itin.totalDuration.toDouble();

      for (var leg in itin.allJourney.flights) {
        final airline = leg.flightAirline;
        if (!_availableAirlines.contains(airline.airlineCode)) {
          _availableAirlines.add(airline.airlineCode);
          _airlineNames[airline.airlineCode] = airline.airlineName;
        }
      }
    }
    _absMaxPrice += 10;
  }

  void setSortType(SortType type) {
    _currentSort = type;
    applyFilters();
  }

  void applyFilters() {
    _filteredItineraries = _allItineraries.where((itin) {
      // Price
      if (itin.itinTotalFare.amount < _filters.minPrice || itin.itinTotalFare.amount > _filters.maxPrice) return false;

      // Stops
      int stops = 0;
      for (var f in itin.allJourney.flights) {
        if (f.stopsNum > stops) stops = f.stopsNum;
      }
      int stopCategory = stops >= 2 ? 2 : stops;
      if (!_filters.allowedStops.contains(stopCategory)) return false;

      // Airlines
      bool airlineAllowed = false;
      for (var leg in itin.allJourney.flights) {
        if (_filters.allowedAirlines.contains(leg.flightAirline.airlineCode)) {
          airlineAllowed = true;
          break;
        }
      }
      if (!airlineAllowed) return false;

      // Refundability
      if (_filters.isRefundable != null) {
        if (itin.isRefundable != _filters.isRefundable) {
          return false;
        }
      }

      // Duration
      if (itin.totalDuration > _filters.maxDuration) {
        return false;
      }

      // Same Airline
      if (_filters.sameAirline) {
        final firstAirline = itin.allJourney.flights.first.flightAirline.airlineCode;
        if (itin.allJourney.flights.any((f) => f.flightAirline.airlineCode != firstAirline)) return false;
      }

      // Experience (Overnight)
      if (_filters.overnight) {
        bool hasOvernight = false;
        for (var leg in itin.allJourney.flights) {
          for (var seg in leg.flightDTO) {
            final dep = DateTime.parse(seg.departureDate);
            final arr = DateTime.parse(seg.arrivalDate);
            if (arr.day != dep.day) {
              hasOvernight = true;
              break;
            }
          }
          if (hasOvernight) break;
        }
        if (!hasOvernight) return false;
      }

      // Schedules
      if (!_checkSchedules(itin)) return false;

      return true;
    }).toList();

    _sortResults();
    notifyListeners();
  }

  bool _checkSchedules(AirItinerary itin) {
    final outbound = itin.allJourney.flights[0];
    if (!_isTimeInRange(outbound.flightDTO.first.deptTime, _filters.minOutboundDept, _filters.maxOutboundDept)) return false;
    if (!_isTimeInRange(outbound.flightDTO.last.landTime, _filters.minOutboundArr, _filters.maxOutboundArr)) return false;

    if (itin.allJourney.flights.length > 1) {
      final back = itin.allJourney.flights[1];
      if (!_isTimeInRange(back.flightDTO.first.deptTime, _filters.minReturnDept, _filters.maxReturnDept)) return false;
      if (!_isTimeInRange(back.flightDTO.last.landTime, _filters.minReturnArr, _filters.maxReturnArr)) return false;
    }

    return true;
  }

  bool _isTimeInRange(String timeStr, double minMin, double maxMin) {
    final parts = timeStr.split(':');
    if (parts.length < 2) return true;
    final totalMin = int.parse(parts[0]) * 60 + int.parse(parts[1]);
    return totalMin >= minMin && totalMin <= maxMin;
  }

  void _sortResults() {
    switch (_currentSort) {
      case SortType.cheapest:
        _filteredItineraries.sort((a, b) => a.itinTotalFare.amount.compareTo(b.itinTotalFare.amount));
        break;
      case SortType.shortest:
        _filteredItineraries.sort((a, b) => a.totalDuration.compareTo(b.totalDuration));
        break;
      case SortType.experience:
        _filteredItineraries.sort((a, b) => a.experiance.compareTo(b.experiance));
        break;
      case SortType.departureEarliest:
        _filteredItineraries.sort((a, b) => DateTime.parse(a.deptDate).compareTo(DateTime.parse(b.deptDate)));
        break;
      case SortType.departureLatest:
        _filteredItineraries.sort((a, b) => DateTime.parse(b.deptDate).compareTo(DateTime.parse(a.deptDate)));
        break;
    }
  }

  void resetFilters() {
    _currentSort = SortType.cheapest;
    _filters.reset(_absMinPrice, _absMaxPrice, _absMaxDuration, _availableAirlines);
    applyFilters();
  }

  Future<void> loadBrandedFares(AirItinerary itinerary) async {
    final sid = _response?.searchCriteria?.searchId ?? '';
    if (sid.isEmpty) return;
    _isBrandedFaresLoading = true;
    _brandedFareResponse = null;
    notifyListeners();
    _brandedFareResponse = await _apiService.getBrandedFares(sid, itinerary.sequenceNum, itinerary.pKey, itinerary.pcc);
    _isBrandedFaresLoading = false;
    notifyListeners();
  }

  Future<void> loadFareRules(AirItinerary itinerary) async {
    final sid = _response?.searchCriteria?.searchId ?? '';
    if (sid.isEmpty) return;
    _isFareRulesLoading = true;
    _fareRulesResponse = null;
    notifyListeners();
    _fareRulesResponse = await _apiService.getFareRules(sid, itinerary.sequenceNum, itinerary.pKey);
    _isFareRulesLoading = false;
    notifyListeners();
  }

  void clearDetails() {
    _brandedFareResponse = null;
    _fareRulesResponse = null;
    _isBrandedFaresLoading = false;
    _isFareRulesLoading = false;
    notifyListeners();
  }
}

