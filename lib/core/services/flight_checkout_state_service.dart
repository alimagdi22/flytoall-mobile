import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/flight_result_models.dart';
import '../api/flight_checkout_api_service.dart';

class FlightCheckoutStateService extends ChangeNotifier {
  final FlightCheckoutApiService _apiService;

  FlightCheckoutStateService(this._apiService);

  // --- State Variables ---
  int _currentStep = 0;
  int get currentStep => _currentStep;

  SelectedFlightResponse? _selectedFlight;
  SelectedFlightResponse? get selectedFlight => _selectedFlight;

  AirItinerary? _originalItinerary;
  AirItinerary? get originalItinerary => _originalItinerary;

  AirItinerary? get checkoutItinerary {
    final flightItin = _selectedFlight?.airItineraryDTO;
    if (flightItin != null && (flightItin.itinTotalFare.amount) > 0) {
      return flightItin;
    }
    return _originalItinerary;
  }

  SearchCriteria? _searchCriteria;
  SearchCriteria? get searchCriteria => _searchCriteria;

  FlightSearchResponse? _brandedFares;
  FlightSearchResponse? get brandedFares => _brandedFares;

  Brand? _selectedBrand;
  Brand? get selectedBrand => _selectedBrand;

  List<FlightOfflineService> _offlineServices = [];
  List<FlightOfflineService> get offlineServices => _offlineServices;

  List<MergedGate> _paymentGateways = [];
  List<MergedGate> get paymentGateways => _paymentGateways;

  MergedGate? _selectedGateway;
  MergedGate? get selectedGateway => _selectedGateway;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _saveBookingLoader = false;
  bool get saveBookingLoader => _saveBookingLoader;

  bool _payLaterLoader = false;
  bool get payLaterLoader => _payLaterLoader;

  bool? _payLaterSuccess;
  bool? get payLaterSuccess => _payLaterSuccess;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // --- Form Data ---
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  String? selectedContactCountry;
  String? selectedContactCountryCode;

  final List<PassengerFormData> passengers = [];
  List<Country> countries = [];

  // --- Initialization ---

  void initCheckout(AirItinerary itinerary) {
    _currentStep = 0;
    _selectedFlight = null;
    _brandedFares = null;
    _selectedBrand = null;
    _offlineServices = [];
    _paymentGateways = [];
    _selectedGateway = null;
    _errorMessage = null;
    _searchCriteria = null;
    _originalItinerary = itinerary;

    emailController.clear();
    phoneController.clear();
    passengers.clear();

    fetchCheckoutData(itinerary, criteria: null);
    fetchCountries();
  }

  Future<void> fetchCountries() async {
    try {
      countries = await _apiService.getCountries('en');
      
      // Set default (Egypt if available)
      if (countries.isNotEmpty) {
        final egypt = countries.firstWhere(
          (c) => c.pseudoCountryCode.toUpperCase() == 'EG',
          orElse: () => countries.first,
        );
        selectedContactCountry = egypt.pseudoCountryCode;
        selectedContactCountryCode = egypt.phoneCode?.toString() ?? "";
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching countries: $e');
    }
  }

  void setContactCountry(Country country) {
    selectedContactCountry = country.pseudoCountryCode;
    selectedContactCountryCode = country.phoneCode?.toString() ?? "";
    notifyListeners();
  }

  void initWithCriteria(AirItinerary itinerary, SearchCriteria? criteria) {
    _currentStep = 0;
    _selectedFlight = null;
    _brandedFares = null;
    _selectedBrand = null;
    _offlineServices = [];
    _paymentGateways = [];
    _selectedGateway = null;
    _errorMessage = null;
    _searchCriteria = criteria;
    _originalItinerary = itinerary;

    emailController.clear();
    phoneController.clear();
    passengers.clear();

    fetchCheckoutData(itinerary, criteria: criteria);
  }

  Future<void> fetchCheckoutData(AirItinerary itinerary, {SearchCriteria? criteria}) async {
    _originalItinerary = itinerary;
    if (criteria != null) _searchCriteria = criteria;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final searchId = itinerary.searchCriteria?.searchId ?? _searchCriteria?.searchId ?? '';
      final sequenceNum = itinerary.sequenceNum;
      final providerKey = itinerary.pKey;
      final pcc = itinerary.pcc;

      // Parallelize API calls for better performance
      final results = await Future.wait([
        _apiService.getSelectedFlight(
          searchId: searchId,
          sequenceNum: sequenceNum,
          providerKey: providerKey,
          pcc: pcc,
        ),
        _apiService.getBrandedFares(
          searchId: searchId,
          sequenceNum: sequenceNum,
          providerKey: providerKey,
          pcc: pcc,
        ),
        _apiService.getOfflineServices(
          searchId: searchId,
          pos: pcc,
        ),
      ]);

      _selectedFlight = results[0] as SelectedFlightResponse?;
      _brandedFares = results[1] as FlightSearchResponse?;
      _offlineServices = results[2] as List<FlightOfflineService>;

      if (_selectedFlight?.airItineraryDTO != null) {
        final itin = _selectedFlight!.airItineraryDTO!;
        debugPrint('💰 Checkout Selection Price Log: ${itin.itinTotalFare.amount} ${itin.itinTotalFare.currencyCode}');
      }

      // Initialize Passenger Forms
      if (_selectedFlight != null) {
        _initPassengerForms(_selectedFlight!.searchCriteria);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error fetching checkout data: $e');
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void _initPassengerForms(SearchCriteria criteria) {
    passengers.clear();

    // Default country (Egypt)
    String? defaultCountry;
    if (countries.isNotEmpty) {
      defaultCountry = countries.firstWhere(
        (c) => c.pseudoCountryCode.toUpperCase() == 'EG',
        orElse: () => countries.first,
      ).pseudoCountryCode;
    }

    // Add Adults
    for (int i = 0; i < criteria.adultNum; i++) {
      passengers.add(PassengerFormData(type: 'ADT', nationality: defaultCountry, issuedCountry: defaultCountry));
    }
    // Add Children
    for (int i = 0; i < criteria.childNum; i++) {
      passengers.add(PassengerFormData(type: 'CNN', nationality: defaultCountry, issuedCountry: defaultCountry));
    }
    // Add Infants
    for (int i = 0; i < criteria.infantNum; i++) {
      passengers.add(PassengerFormData(type: 'INF', nationality: defaultCountry, issuedCountry: defaultCountry));
    }
  }

  // --- Actions ---

  Future<void> fetchGateways() async {
    if (checkoutItinerary == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      _paymentGateways = await _apiService.addPaymentGateways(
        userCurrency: _selectedFlight?.searchCriteria.currency ?? checkoutItinerary?.searchCriteria?.currency ?? 'KWD',
        paymentLocation: _selectedFlight?.searchCriteria.pos ?? checkoutItinerary?.searchCriteria?.pos ?? 'EG',
        itineraryJson: checkoutItinerary?.toJson() ?? {},
      );

      // Default selection if available
      if (_paymentGateways.isNotEmpty) {
        _selectedGateway = _paymentGateways.first;
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void setStep(int step) {
    _currentStep = step;
    notifyListeners();
  }

  void selectBrand(Brand? brand) {
    _selectedBrand = brand;
    notifyListeners();
  }

  void selectGateway(MergedGate gateway) {
    _selectedGateway = gateway;
    notifyListeners();
  }

  // --- Calculation ---

  num get totalAmount {
    num amount = 0;
    if (_selectedBrand != null) {
      amount = _selectedBrand!.itinTotalFare.amount;
    } else {
      amount = checkoutItinerary?.itinTotalFare.amount ?? 0;
    }

    // Add Offline Services
    // (Logic for selected offline services would go here)

    // Add Gateway Charges
    if (_selectedGateway != null) {
      amount += _selectedGateway!.amount;
    }

    return amount;
  }

  // --- Validation ---

  bool validateStepOne() {
    if (emailController.text.isEmpty || !emailController.text.contains('@')) return false;
    if (phoneController.text.isEmpty) return false;
    return true;
  }

  bool validateStepTwo(String departureDateStr) {
    final departureDate = DateTime.tryParse(departureDateStr) ?? DateTime.now();
    bool allValid = true;
    for (var p in passengers) {
      if (!p.validate(departureDate)) {
        allValid = false;
      }
    }
    notifyListeners();
    if (_selectedGateway == null) return false;
    return allValid;
  }

  // --- Final Booking ---

  Future<dynamic> processBooking() async {
    if (_selectedFlight == null || _selectedGateway == null) return null;

    _saveBookingLoader = true;
    _payLaterLoader = false;
    _payLaterSuccess = null;
    _errorMessage = null;
    notifyListeners();

    try {
      final body = _generateBookingBody();
      final response = await _apiService.bookItinerary(body);

      final savedBooking = response['savedBookingResponse'];
      final paymentView = response['getPaymentViewResponse'];

      if (savedBooking != null && savedBooking['hgNumber'] != null) {
        final hg = savedBooking['hgNumber'];
        final sid = _selectedFlight!.searchCriteria.searchId;

        // If PayLater, call the payLater API
        if (_selectedGateway!.gatewayType.toLowerCase() == 'paylater') {
          _saveBookingLoader = false;
          _payLaterLoader = true;
          notifyListeners();

          final payLaterRes = await _apiService.payLater(sid, hg);
          
          _payLaterLoader = false;
          if (payLaterRes['status'] == 'Valid' || payLaterRes['status'] == 'Success') {
            _payLaterSuccess = true;
            notifyListeners();
            return {'status': 'PayLaterSuccess', 'response': payLaterRes};
          } else {
            _payLaterSuccess = false;
            _errorMessage = payLaterRes['errorMessage'] ?? 'PayLater validation failed';
            notifyListeners();
            return {'status': 'PayLaterError', 'message': _errorMessage};
          }
        }

        // Otherwise, start normal payment process
        String? tokValue;
        if (paymentView != null && paymentView['link'] != null) {
          final String link = paymentView['link'];
          final uri = Uri.tryParse(link);
          if (uri != null && uri.queryParameters.containsKey('tok')) {
            tokValue = uri.queryParameters['tok'];
          }
        }

        final redirectUrl = await _apiService.startPaymentProcess(
          hg: hg,
          sid: sid,
          token: tokValue ?? '',
          paymentMethod: _selectedGateway!.paymentMethod,
          gatewayCharges: _selectedGateway!.amount.toString(),
          gatewayType: _selectedGateway!.gatewayType,
        );

        _saveBookingLoader = false;
        notifyListeners();
        return {'status': 'Redirect', 'url': redirectUrl};
      } else {
        throw Exception(response['errorMessage'] ?? 'Booking failed');
      }
    } catch (e) {
      _saveBookingLoader = false;
      _payLaterLoader = false;
      _payLaterSuccess = false;
      _errorMessage = e.toString();
      notifyListeners();
      return {'status': 'Error', 'message': e.toString()};
    }
  }

  void closePayLaterPopup(bool success) {
    _payLaterSuccess = null;
    _payLaterLoader = false;
    notifyListeners();
  }

  Map<String, dynamic> _generateBookingBody() {
    // This should strictly match the expected backend structure from rp-travel-ui
    return {
      "checkOutDetails": {
        "bookingEmail": emailController.text,
        "DiscountCode": "",
        "passengersDetails": passengers.asMap().entries.map((entry) {
          final idx = entry.key;
          final p = entry.value;
          
          String countryName = "";
          if (p.issuedCountry != null && countries.isNotEmpty) {
             try {
               final country = countries.firstWhere((c) => c.pseudoCountryCode == p.issuedCountry);
               countryName = country.countryName;
             } catch (_) {
               countryName = "";
             }
          }

          return p.toJson(
            phone: idx == 0 ? phoneController.text : "",
            code: idx == 0 ? (selectedContactCountryCode ?? "") : "",
            contactEmail: emailController.text,
            position: idx + 1,
            countryName: countryName,
          );
        }).toList(),
        "UserCurrency": _selectedFlight!.searchCriteria.currency,
      },
      "offlineServices": {
        "UserSeletedInsurance": {"ProductId": ""},
        "UserSeletedServices": {"SeletedServicesCodes": []},
      },
      "searchId": _selectedFlight!.searchCriteria.searchId,
      "sequenceNumber": checkoutItinerary?.sequenceNum,
      "providerKey": checkoutItinerary?.pKey ?? "",
      "pcc": _selectedFlight?.pcc.isNotEmpty == true
          ? _selectedFlight!.pcc
          : (checkoutItinerary?.pcc ?? ""),
      "token": "",
      "ip": "1.1.1.1",
      "pos": _selectedFlight!.searchCriteria.pos,
      "notifyToken": "",
      "language": _selectedFlight!.searchCriteria.language,
    };
  }
  void refresh() {
    notifyListeners();
  }
}

class PassengerFormData {
  final String type;
  String title = 'Mr';
  final TextEditingController firstName = TextEditingController();
  final TextEditingController lastName = TextEditingController();
  DateTime? dob;
  String? nationality;
  String? passportNumber;
  DateTime? passportExpiry;
  String? issuedCountry;

  final GlobalKey formKey = GlobalKey();
  bool showErrors = false;

  PassengerFormData({required this.type, this.nationality, this.issuedCountry});

  bool validate(DateTime departureDate) {
    showErrors = true;
    if (firstName.text.length < 2) return false;
    if (lastName.text.length < 2) return false;
    if (dob == null) return false;
    if (nationality == null || nationality!.isEmpty) return false;
    if (passportNumber == null || passportNumber!.isEmpty) return false;
    if (passportExpiry == null) return false;
    if (issuedCountry == null || issuedCountry!.isEmpty) return false;

    // Age validation
    final age = _calculateAge(dob!, departureDate);
    if (type == 'ADT' && age < 12) return false;
    if (type == 'CNN' && (age < 2 || age >= 12)) return false;
    if (type == 'INF' && age >= 2) return false;

    return true;
  }

  int _calculateAge(DateTime birthDate, DateTime referenceDate) {
    int age = referenceDate.year - birthDate.year;
    if (referenceDate.month < birthDate.month ||
        (referenceDate.month == birthDate.month && referenceDate.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  Map<String, dynamic> toJson({String? phone, String? code, String? contactEmail, int? position, String? countryName}) {
    final dateFormat = DateFormat('yyyy-MM-dd');
    return {
      "title": title,
      "firstName": firstName.text,
      "middleName": "",
      "lastName": lastName.text,
      "email": contactEmail ?? "",
      "dateOfBirth": dob != null ? dateFormat.format(dob!) : "",
      "nationality": nationality ?? "",
      "PassportNumber": passportNumber ?? "",
      "PassportExpiry": passportExpiry != null ? dateFormat.format(passportExpiry!) : "",
      "IssuedCountry": issuedCountry ?? "",
      "isIssuedCountrySelected": true,
      "PassengerType": type,
      "countryOfResidence": issuedCountry ?? "",
      "countryCode": code ?? "",
      "phoneNumber": phone ?? "",
      "position": position ?? 1,
      "birthDate": dob != null ? {"year": dob!.year, "month": dob!.month, "day": dob!.day} : null,
      "PassportExpiration": passportExpiry != null ? {"year": passportExpiry!.year, "month": passportExpiry!.month, "day": passportExpiry!.day} : null,
      "countryName": countryName ?? "",
    };
  }
}
