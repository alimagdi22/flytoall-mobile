import 'package:flutter/foundation.dart';
import 'api_client.dart';
import 'environment.dart';
import '../../models/flight_result_models.dart';

class FlightResultApiService {
  final ApiClient _apiClient;

  FlightResultApiService(this._apiClient);

  Future<FlightSearchResult?> searchFlight(SearchFlightModule searchReq) async {
    try {
      final path = '/flights/flightsSearch/'
          '${searchReq.lan}/'
          '${searchReq.currency}/'
          '${searchReq.pointOfReservation}/'
          '${searchReq.flightType}/'
          '${searchReq.flightsInfo}/'
          '${searchReq.passengers}/'
          '${searchReq.cClass}/'
          '${searchReq.showDirect}/all/0/0/Direct';

      final response = await _apiClient.dio.get(
        '${Environment.searchFlow}$path',
        queryParameters: {
          'searchID': searchReq.searchId,
          'DestinationType': searchReq.destinationType,
        },
      );

      if (response.data != null) {
        return FlightSearchResult.fromJson(response.data);
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error in FlightResultApiService.searchFlight: $e');
      rethrow;
    }
  }
  Future<FlightSearchResponse?> getBrandedFares(String sid, int seq, String pKey, String pcc) async {
    try {
      final response = await _apiClient.dio.get(
        '${Environment.fareRules}/api/GetBrandedFares',
        queryParameters: {
          'SId': sid,
          'SeqNum': seq,
          'PKey': pKey,
          'Pcc': pcc,
        },
      );

      if (response.data != null) {
        return FlightSearchResponse.fromJson(response.data);
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error in FlightResultApiService.getBrandedFares: $e');
      return null;
    }
  }

  Future<FareRulesResponse?> getFareRules(String sid, int seq, String pKey) async {
    try {
      final response = await _apiClient.dio.get(
        '${Environment.fareRules}/api/GetFareRules',
        queryParameters: {
          'SId': sid,
          'SeqNum': seq,
          'PKey': pKey,
        },
      );

      if (response.data != null) {
        return FareRulesResponse.fromJson(response.data);
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error in FlightResultApiService.getFareRules: $e');
      return null;
    }
  }

  Future<FlightResultsPollingResponse?> getFlightsResults(String searchId) async {
    try {
      final response = await _apiClient.dio.get(
        '${Environment.searchFlow}/Flights/FlightsResults',
        queryParameters: {
          'SearchId': searchId,
        },
      );

      if (response.data != null) {
        return FlightResultsPollingResponse.fromJson(response.data);
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error in FlightResultApiService.getFlightsResults: $e');
      rethrow;
    }
  }
}
