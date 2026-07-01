import 'package:dio/dio.dart';
import 'api_client.dart';
import 'environment.dart';
import '../../models/flight_result_models.dart';

class FlightCheckoutApiService {
  final ApiClient _apiClient;

  FlightCheckoutApiService(this._apiClient);

  Dio get _dio => _apiClient.dio;

  /// Fetches detailed information about a selected flight.
  Future<SelectedFlightResponse> getSelectedFlight({
    required String searchId,
    required int sequenceNum,
    required String providerKey,
    required String pcc,
  }) async {
    try {
      final response = await _dio.get(
        '${Environment.searchFlow}/api/GetSelectedFlight',
        queryParameters: {
          'searchid': searchId,
          'SequenceNum': sequenceNum,
          'PKey': providerKey,
          'sCode': pcc,
        },
      );

      if (response.statusCode == 200) {
        return SelectedFlightResponse.fromJson(response.data);
      } else {
        throw Exception(
          'Failed to load selected flight: ${response.statusCode}',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Fetches branded fares for the selected flight.
  Future<FlightSearchResponse> getBrandedFares({
    required String searchId,
    required int sequenceNum,
    required String providerKey,
    required String pcc,
  }) async {
    try {
      final response = await _dio.get(
        '${Environment.fareRules}/api/GetBrandedFares',
        queryParameters: {
          'SId': searchId,
          'SeqNum': sequenceNum,
          'PKey': providerKey,
          'Pcc': pcc,
        },
      );

      if (response.statusCode == 200) {
        return FlightSearchResponse.fromJson(response.data);
      } else {
        throw Exception('Failed to load branded fares: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Fetches offline services (add-ons) for the flight.
  Future<List<FlightOfflineService>> getOfflineServices({
    required String searchId,
    required String pos,
  }) async {
    try {
      final response = await _dio.get(
        '${Environment.bookingFlow}/api/GetOfflineServices',
        queryParameters: {'SID': searchId, 'POS': pos},
      );

      if (response.statusCode == 200) {
        return (response.data as List)
            .map((s) => FlightOfflineService.fromJson(s))
            .toList();
      } else {
        throw Exception(
          'Failed to load offline services: ${response.statusCode}',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Fetches available countries for nationality/issued country.
  Future<List<Country>> getCountries(String lang) async {
    try {
      final response = await _dio.get(
        '${Environment.backOffice}/api/GetAllCountriesByLangName',
        queryParameters: {'LangCode': lang},
      );

      if (response.statusCode == 200) {
        return (response.data as List).map((c) => Country.fromJson(c)).toList();
      } else {
        throw Exception('Failed to load countries: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Fetches available payment gateways.
  Future<List<MergedGate>> addPaymentGateways({
    required String userCurrency,
    required String paymentLocation,
    required Map<String, dynamic> itineraryJson,
  }) async {
    try {
      final response = await _dio.post(
        '${Environment.bookingFlow}/api/checkoutApplyPaymentGateway',
        queryParameters: {
          'UserCurrency': userCurrency,
          'PaymentLocation': paymentLocation,
        },
        data: itineraryJson,
      );

      if (response.statusCode == 200) {
        return (response.data as List).map((s) {
          final charge = s;
          final method = charge['paymentMethod'] ?? '';
          final gate = _findGateway(method);
          return MergedGate.fromJson({
            ...charge,
            'cardImg': gate['cardImg'],
            'GatewayType': charge['paymentMethod'],
            'PaymentMethod': gate['PaymentMethod'],
          });
        }).toList();
      } else {
        throw Exception(
          'Failed to load payment gateways: ${response.statusCode}',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  Map<String, String> _findGateway(String gatewayType) {
    final type = gatewayType.trim().toLowerCase();

    // Mapping from Angular FlightCheckoutApiService
    final List<Map<String, String>> gates = [
      {
        'PaymentMethod': 'fss',
        'cardImg': 'assets/cards/visamaster.png',
        'GatewayType': 'FSSCard',
      },
      {
        'PaymentMethod': 'Paytabscc',
        'cardImg': 'assets/cards/visamaster.png',
        'GatewayType': 'Paytabscc',
      },
      {
        'PaymentMethod': 'fss',
        'cardImg': 'assets/cards/checkout_masterdebit.png',
        'GatewayType': 'FSSMasterDebit',
      },
      {
        'PaymentMethod': 'fss',
        'cardImg': 'assets/cards/checkout_mastercredit.png',
        'GatewayType': 'FSSMasterCredit',
      },
      {
        'PaymentMethod': 'fss',
        'cardImg': 'assets/cards/checkout_visadebit.png',
        'GatewayType': 'FSSVisaDebit',
      },
      {
        'PaymentMethod': 'fss',
        'cardImg': 'assets/cards/checkout_visacredit.png',
        'GatewayType': 'FSSVisaCredit',
      },
      {
        'PaymentMethod': 'HostedKnet',
        'cardImg': 'assets/cards/KNETL.svg',
        'GatewayType': 'HostedKnet',
      },
      {
        'PaymentMethod': 'knet',
        'cardImg': 'assets/cards/KNETL.svg',
        'GatewayType': 'Knet',
      },
      {
        'PaymentMethod': 'OttuKnet',
        'cardImg': 'assets/cards/KNETL.svg',
        'GatewayType': 'OttuKnet',
      },
      {
        'PaymentMethod': 'mada',
        'cardImg': 'assets/cards/mada.png',
        'GatewayType': 'Mada',
      },
      {
        'PaymentMethod': 'cards',
        'cardImg': 'assets/cards/checkout_masterdebit.png',
        'GatewayType': 'TapMasterDebit',
      },
      {
        'PaymentMethod': 'cards',
        'cardImg': 'assets/cards/checkout_mastercredit.png',
        'GatewayType': 'TapMasterCredit',
      },
      {
        'PaymentMethod': 'cards',
        'cardImg': 'assets/cards/checkout_visadebit.png',
        'GatewayType': 'TapVisaDebit',
      },
      {
        'PaymentMethod': 'cards',
        'cardImg': 'assets/cards/checkout_visacredit.png',
        'GatewayType': 'TapVisaCredit',
      },
      {
        'PaymentMethod': 'PnetCC',
        'cardImg': 'assets/cards/visamaster.png',
        'GatewayType': 'PnetCard',
      },
      {
        'PaymentMethod': 'PnetCC',
        'cardImg': 'assets/cards/checkout_masterdebit.png',
        'GatewayType': 'PnetMasterDebit',
      },
      {
        'PaymentMethod': 'PnetCC',
        'cardImg': 'assets/cards/checkout_mastercredit.png',
        'GatewayType': 'PnetMasterCredit',
      },
      {
        'PaymentMethod': 'PnetCC',
        'cardImg': 'assets/cards/checkout_visadebit.png',
        'GatewayType': 'PnetVisaDebit',
      },
      {
        'PaymentMethod': 'PnetCC',
        'cardImg': 'assets/cards/checkout_visacredit.png',
        'GatewayType': 'PnetVisaCredit',
      },
      {
        'PaymentMethod': 'pnetKnet',
        'cardImg': 'assets/cards/KNETL.svg',
        'GatewayType': 'PnetKnet',
      },
      {
        'PaymentMethod': 'myfatoorahcc',
        'cardImg': 'assets/cards/visamaster.png',
        'GatewayType': 'MyFatoorahCard',
      },
      {
        'PaymentMethod': 'myfatoorahcc',
        'cardImg': 'assets/cards/checkout_masterdebit.png',
        'GatewayType': 'MyFatoorahMasterDebit',
      },
      {
        'PaymentMethod': 'myfatoorahcc',
        'cardImg': 'assets/cards/checkout_mastercredit.png',
        'GatewayType': 'MyFatoorahMasterCredit',
      },
      {
        'PaymentMethod': 'myfatoorahcc',
        'cardImg': 'assets/cards/checkout_visadebit.png',
        'GatewayType': 'MyFatoorahVisaDebit',
      },
      {
        'PaymentMethod': 'myfatoorahcc',
        'cardImg': 'assets/cards/checkout_visacredit.png',
        'GatewayType': 'MyFatoorahVisaCredit',
      },
      {
        'PaymentMethod': 'MyFatoorahKnet',
        'cardImg': 'assets/cards/KNETL.svg',
        'GatewayType': 'MyFatoorahKnet',
      },
      {
        'PaymentMethod': 'dafa3nycc',
        'cardImg': 'assets/cards/visamaster.png',
        'GatewayType': 'Dafa3nyCC',
      },
      {
        'PaymentMethod': 'dafa3nycc',
        'cardImg': 'assets/cards/checkout_masterdebit.png',
        'GatewayType': 'dafa3nymasterdebit',
      },
      {
        'PaymentMethod': 'dafa3nycc',
        'cardImg': 'assets/cards/checkout_mastercredit.png',
        'GatewayType': 'dafa3nymastercredit',
      },
      {
        'PaymentMethod': 'dafa3nycc',
        'cardImg': 'assets/cards/checkout_visadebit.png',
        'GatewayType': 'dafa3nyvisadebit',
      },
      {
        'PaymentMethod': 'dafa3nycc',
        'cardImg': 'assets/cards/checkout_visacredit.png',
        'GatewayType': 'dafa3nyvisaCredit',
      },
      {
        'PaymentMethod': 'MPGS',
        'cardImg': 'assets/cards/visamaster.png',
        'GatewayType': 'MPGS',
      },
      {
        'PaymentMethod': 'OttuCard',
        'cardImg': 'assets/cards/visamaster.png',
        'GatewayType': 'OttuCard',
      },
      {
        'PaymentMethod': 'PayLater',
        'cardImg': 'assets/cards/pay-later.png',
        'GatewayType': 'PayLater',
      },
    ];

    final found = gates.firstWhere(
      (g) => g['GatewayType']!.toLowerCase() == type,
      orElse: () => {
        'PaymentMethod': gatewayType,
        'cardImg': 'assets/cards/visamaster.png',
        'GatewayType': gatewayType,
      },
    );

    return found;
  }

  /// Final booking call.
  Future<Map<String, dynamic>> bookItinerary(Map<String, dynamic> body) async {
    try {
      final response = await _dio.post(
        '${Environment.bookingFlow}/api/BookItinerary',
        data: body,
      );

      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Failed to book itinerary: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Pay later API.
  Future<Map<String, dynamic>> payLater(
    String searchId,
    String hgNumber,
  ) async {
    try {
      final response = await _dio.get(
        '${Environment.bookingFlow}/api/PayLater',
        queryParameters: {'searchId': searchId, 'hgNumber': hgNumber},
      );

      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Failed to process PayLater: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Starts the payment process and gets redirection URL.
  Future<String> startPaymentProcess({
    required String hg,
    required String sid,
    required String token,
    required String paymentMethod,
    required String gatewayCharges,
    required String gatewayType,
    String payToken = '',
  }) async {
    try {
      final response = await _dio.get(
        '${Environment.prepay}/api/startpaymentProcess',
        queryParameters: {
          'HG': hg,
          'payToken': payToken,
          'SId': sid,
          'Tok': token,
          'paymentMethod': paymentMethod,
          'GatewayCharges': gatewayCharges,
          'GatewayType': gatewayType,
        },
      );

      if (response.statusCode == 200) {
        final data = PaymentDataResponse.fromJson(response.data);
        if (data.status == 0 && data.paymentResult != null) {
          return data.paymentResult!.redirectUrl;
        } else {
          throw Exception(data.message);
        }
      } else {
        throw Exception(
          'Failed to start payment process: ${response.statusCode}',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Creates an MPGS session for credit card payments.
  Future<String> createMPGSSession({
    required String paymentMethod,
    double? amount,
    String? currency,
  }) async {
    try {
      final response = await _dio.get(
        '${Environment.prepay}/api/CreateMPGsSession',
        queryParameters: {
          'paymentMethod': paymentMethod,
          'amount': amount?.toString() ?? '',
          'currency': currency ?? '',
          'hgnumber': '',
          'hgToken': '',
          'email': '',
        },
      );

      if (response.statusCode == 200) {
        return response.data.toString();
      } else {
        throw Exception(
          'Failed to create MPGS session: ${response.statusCode}',
        );
      }
    } catch (e) {
      rethrow;
    }
  }
}
