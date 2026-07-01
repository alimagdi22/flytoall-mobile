import 'package:flutter/foundation.dart';
import 'api_client.dart';
import 'environment.dart';
import '../../models/global_models.dart';

class AirportResponse {
  final String code;
  final String name;
  final String city;
  final String country;
  final Map<String, dynamic> rawJson;
  
  AirportResponse({
    required this.code,
    required this.name,
    required this.city,
    required this.country,
    required this.rawJson,
  });

  factory AirportResponse.fromJson(Map<String, dynamic> json, String lang) {
    final data = json[lang] ?? json['en'] ?? json['ar'] ?? json;
    
    return AirportResponse(
      code: data['airportCode'] ?? data['cityCode'] ?? '',
      name: data['airportName'] ?? data['cityName'] ?? '',
      city: data['cityName'] ?? '',
      country: data['countryName'] ?? '',
      rawJson: json,
    );
  }

  AirportResponse withLanguage(String lang) {
    return AirportResponse.fromJson(rawJson, lang);
  }
}

class FlightSearchApiService {
  final ApiClient _apiClient;

  FlightSearchApiService(this._apiClient);

  Future<List<AirportResponse>> searchAirports(String searchString, {String lang = 'en'}) async {
    try {
      final response = await _apiClient.dio.get(
        '${Environment.backOffice}/api/Airports',
        queryParameters: {'searchStr': searchString},
      );
      
      if (response.data is List) {
        final dataList = response.data as List;
        return dataList
            .map((json) {
              try {
                return AirportResponse.fromJson(json, lang);
              } catch (e) {
                debugPrint('❌ Error parsing airport json: $json \nError: $e');
                return null;
              }
            })
            .whereType<AirportResponse>()
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('❌ Airport Search Exception: $e');
      return [];
    }
  }

  Future<List<CurrencyModel>> getCurrencies(String baseCurrency) async {
    try {
      final response = await _apiClient.dio.get(
        '${Environment.admin}/api/CurrencyApi',
        queryParameters: {'currency': baseCurrency},
      );
      
      if (response.data is List) {
        return (response.data as List)
            .map((json) => CurrencyModel.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('❌ Error fetching currencies: $e');
      return [];
    }
  }

  Future<PointOfSaleModel?> getPointOfSale() async {
    try {
      // First get IP
      final ipResponse = await _apiClient.dio.get('https://api.ipify.org/?format=json');
      final ip = ipResponse.data['ip'];
      
      // Then get location info
      final posResponse = await _apiClient.dio.get('https://ipapi.co/$ip/json/');
      return PointOfSaleModel.fromJson(posResponse.data);
    } catch (e) {
      debugPrint('❌ Error fetching POS: $e');
      return null;
    }
  }
}
