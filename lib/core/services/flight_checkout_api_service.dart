import 'package:dio/dio.dart';
import '../api/api_client.dart';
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
        '/SearchFlow/api/GetSelectedFlight',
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
        throw Exception('Failed to load selected flight: ${response.statusCode}');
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
        '/FareRules/api/GetBrandedFares',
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
        '/BookingFlow/api/GetOfflineServices',
        queryParameters: {
          'SID': searchId,
          'POS': pos,
        },
      );

      if (response.statusCode == 200) {
        return (response.data as List)
            .map((s) => FlightOfflineService.fromJson(s))
            .toList();
      } else {
        throw Exception('Failed to load offline services: ${response.statusCode}');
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
        '/BookingFlow/api/checkoutApplyPaymentGateway',
        queryParameters: {
          'UserCurrency': userCurrency,
          'PaymentLocation': paymentLocation,
        },
        data: itineraryJson,
      );

      if (response.statusCode == 200) {
        return (response.data as List)
            .map((s) => MergedGate.fromJson({
                  ...s,
                  'cardImg': _getGatewayImage(s['paymentMethod'] ?? ''),
                  'GatewayType': s['paymentMethod'],
                  'PaymentMethod': s['paymentMethod'],
                }))
            .toList();
      } else {
        throw Exception('Failed to load payment gateways: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  String _getGatewayImage(String type) {
    switch (type.toLowerCase()) {
      case 'hostedknet':
      case 'knet':
      case 'ottuknet':
      case 'myfatoorahknet':
      case 'pnetknet':
        return 'assets/cards/KNETL.svg';
      case 'mada':
        return 'assets/cards/mada.png';
      case 'paylater':
        return 'assets/cards/pay-later.png';
      default:
        return 'assets/cards/visamaster.png';
    }
  }

  /// Final booking call.
  Future<Map<String, dynamic>> bookItinerary(Map<String, dynamic> body) async {
    try {
      final response = await _dio.post(
        '/BookingFlow/api/BookItinerary',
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
  Future<Map<String, dynamic>> payLater(String searchId, String hgNumber) async {
    try {
      final response = await _dio.get(
        '/BookingFlow/api/PayLater',
        queryParameters: {
          'searchId': searchId,
          'hgNumber': hgNumber,
        },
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
        '/PrePay/api/startpaymentProcess',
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
        throw Exception('Failed to start payment process: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}
