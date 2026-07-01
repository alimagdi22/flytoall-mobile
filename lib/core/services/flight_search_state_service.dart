import 'package:flutter/material.dart';
import '../api/flight_search_api_service.dart';

enum TripType { oneWay, roundTrip, multiCity }

enum CabinClass { economy, premiumEconomy, business, first }

class PassengerCount {
  int adults;
  int children;
  int infants;

  PassengerCount({this.adults = 1, this.children = 0, this.infants = 0});

  int get total => adults + children + infants;
}

class FlightSegment {
  AirportResponse? origin;
  AirportResponse? destination;
  DateTime? departureDate;

  FlightSegment({this.origin, this.destination, this.departureDate});
}

class FlightSearchStateService extends ChangeNotifier {
  final FlightSearchApiService _apiService;

  TripType _tripType = TripType.roundTrip;
  TripType get tripType => _tripType;

  CabinClass _cabinClass = CabinClass.economy;
  CabinClass get cabinClass => _cabinClass;

  PassengerCount _passengers = PassengerCount();
  PassengerCount get passengers => _passengers;

  // Single segment for OneWay/RoundTrip, multiple for MultiCity
  List<FlightSegment> _segments = [FlightSegment()];
  List<FlightSegment> get segments => _segments;

  DateTime? _returnDate;
  DateTime? get returnDate => _returnDate;

  FlightSearchStateService(this._apiService);

  void setTripType(TripType type) {
    _tripType = type;
    if (type == TripType.multiCity) {
      // MultiCity starts with 2 legs minimum
      while (_segments.length < 2) {
        _segments.add(FlightSegment());
      }
    } else {
      // One/RoundTrip only needs one segment
      _segments = [_segments.first];
    }
    notifyListeners();
  }

  /// Adds a new empty flight leg for multi-city (max 4)
  void addSegment() {
    if (_segments.length < 4) {
      // Pre-fill origin with the previous destination so it flows naturally
      final prevDest = _segments.last.destination;
      _segments.add(FlightSegment(origin: prevDest));
      notifyListeners();
    }
  }

  /// Removes a flight leg by index for multi-city (min 2 legs)
  void removeSegment(int index) {
    if (_segments.length > 2 && index >= 0 && index < _segments.length) {
      _segments.removeAt(index);
      notifyListeners();
    }
  }

  void setCabinClass(CabinClass cabinClass) {
    _cabinClass = cabinClass;
    notifyListeners();
  }

  void updatePassengers(int adults, int children, int infants) {
    _passengers = PassengerCount(adults: adults, children: children, infants: infants);
    notifyListeners();
  }

  void updateSegmentOrigin(int index, AirportResponse origin) {
    if (index < _segments.length) {
      _segments[index].origin = origin;
      notifyListeners();
    }
  }

  void updateSegmentDestination(int index, AirportResponse destination) {
    if (index < _segments.length) {
      _segments[index].destination = destination;
      notifyListeners();
    }
  }

  void updateSegmentDate(int index, DateTime date) {
    if (index < _segments.length) {
      _segments[index].departureDate = date;
      notifyListeners();
    }
  }

  void setReturnDate(DateTime date) {
    _returnDate = date;
    notifyListeners();
  }

  void swapOriginDestination(int index) {
    if (index < _segments.length) {
      final temp = _segments[index].origin;
      _segments[index].origin = _segments[index].destination;
      _segments[index].destination = temp;
      notifyListeners();
    }
  }

  String _lastLang = 'en';

  void refreshLanguage(String lang) {
    if (_lastLang == lang) return;
    _lastLang = lang;
    
    for (var segment in _segments) {
      if (segment.origin != null) {
        segment.origin = segment.origin!.withLanguage(lang);
      }
      if (segment.destination != null) {
        segment.destination = segment.destination!.withLanguage(lang);
      }
    }
    notifyListeners();
  }

  Future<List<AirportResponse>> searchAirports(String query) async {
    if (query.length < 3) return [];
    return await _apiService.searchAirports(query, lang: _lastLang);
  }

  bool get isValid {
    if (_segments.isEmpty) return false;
    final firstSegment = _segments.first;
    if (firstSegment.origin == null || firstSegment.destination == null || firstSegment.departureDate == null) {
      return false;
    }
    if (_tripType == TripType.roundTrip && _returnDate == null) {
      return false;
    }
    // For MultiCity: all segments must be fully filled
    if (_tripType == TripType.multiCity) {
      for (final seg in _segments) {
        if (seg.origin == null || seg.destination == null || seg.departureDate == null) {
          return false;
        }
      }
    }
    return true;
  }
}
