import '../../../../core/common/result.dart';
import '../../../../models/flight_result_models.dart';

abstract class FlightRepository {
  Future<Result<FlightSearchResult, String>> searchFlights(SearchFlightModule query);
  Future<Result<SelectedFlightResponse, String>> getSelectedFlight({
    required String searchId,
    required int sequenceNum,
    required String providerKey,
    required String pcc,
  });
  Future<Result<FlightSearchResponse, String>> getBrandedFares({
    required String searchId,
    required int sequenceNum,
    required String providerKey,
    required String pcc,
  });
  Future<Result<List<MergedGate>, String>> getPaymentGateways({
    required String userCurrency,
    required String paymentLocation,
    required Map<String, dynamic> itineraryJson,
  });
  Future<Result<String, String>> startPaymentProcess({
    required String hg,
    required String sid,
    required String token,
    required String paymentMethod,
    required String gatewayCharges,
    required String gatewayType,
  });
}
