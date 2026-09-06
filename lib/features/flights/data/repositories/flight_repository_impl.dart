import '../../../../core/common/result.dart';
import '../../../../core/api/flight_result_api_service.dart';
import '../../../../core/api/flight_checkout_api_service.dart';
import '../../../../models/flight_result_models.dart';
import '../../domain/repositories/flight_repository.dart';

class FlightRepositoryImpl implements FlightRepository {
  final FlightResultApiService _resultApiService;
  final FlightCheckoutApiService _checkoutApiService;

  FlightRepositoryImpl({
    required FlightResultApiService resultApiService,
    required FlightCheckoutApiService checkoutApiService,
  })  : _resultApiService = resultApiService,
        _checkoutApiService = checkoutApiService;

  @override
  Future<Result<FlightSearchResult, String>> searchFlights(SearchFlightModule query) async {
    try {
      final result = await _resultApiService.searchFlight(query);
      if (result != null) {
        return Success(result);
      }
      return const Failure('No flight search results returned.');
    } catch (e) {
      return Failure('Flight search failed: ${e.toString()}');
    }
  }

  @override
  Future<Result<SelectedFlightResponse, String>> getSelectedFlight({
    required String searchId,
    required int sequenceNum,
    required String providerKey,
    required String pcc,
  }) async {
    try {
      final response = await _checkoutApiService.getSelectedFlight(
        searchId: searchId,
        sequenceNum: sequenceNum,
        providerKey: providerKey,
        pcc: pcc,
      );
      return Success(response);
    } catch (e) {
      return Failure('Failed to load selected flight: ${e.toString()}');
    }
  }

  @override
  Future<Result<FlightSearchResponse, String>> getBrandedFares({
    required String searchId,
    required int sequenceNum,
    required String providerKey,
    required String pcc,
  }) async {
    try {
      final response = await _checkoutApiService.getBrandedFares(
        searchId: searchId,
        sequenceNum: sequenceNum,
        providerKey: providerKey,
        pcc: pcc,
      );
      return Success(response);
    } catch (e) {
      return Failure('Failed to load branded fares: ${e.toString()}');
    }
  }

  @override
  Future<Result<List<MergedGate>, String>> getPaymentGateways({
    required String userCurrency,
    required String paymentLocation,
    required Map<String, dynamic> itineraryJson,
  }) async {
    try {
      final response = await _checkoutApiService.addPaymentGateways(
        userCurrency: userCurrency,
        paymentLocation: paymentLocation,
        itineraryJson: itineraryJson,
      );
      return Success(response);
    } catch (e) {
      return Failure('Failed to load payment gateways: ${e.toString()}');
    }
  }

  @override
  Future<Result<String, String>> startPaymentProcess({
    required String hg,
    required String sid,
    required String token,
    required String paymentMethod,
    required String gatewayCharges,
    required String gatewayType,
  }) async {
    try {
      final url = await _checkoutApiService.startPaymentProcess(
        hg: hg,
        sid: sid,
        token: token,
        paymentMethod: paymentMethod,
        gatewayCharges: gatewayCharges,
        gatewayType: gatewayType,
      );
      return Success(url);
    } catch (e) {
      return Failure('Failed to start payment process: ${e.toString()}');
    }
  }
}
