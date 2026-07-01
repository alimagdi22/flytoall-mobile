import 'package:dio/dio.dart';

class MostSearchedFlight {
  final FlightSearchCriteria searchCriteria;
  final double originalPrice;
  final double discountPercentage;

  MostSearchedFlight({
    required this.searchCriteria,
    required this.originalPrice,
    required this.discountPercentage,
  });

  factory MostSearchedFlight.fromJson(Map<String, dynamic> json) {
    return MostSearchedFlight(
      searchCriteria: FlightSearchCriteria.fromJson(json['searchCriteria'] ?? {}),
      originalPrice: (json['originalPrice'] ?? 0).toDouble(),
      discountPercentage: (json['discountPercentage'] ?? 0).toDouble(),
    );
  }
}

class FlightSearchCriteria {
  final String flightType;
  final String selectedFlightClass;
  final int adultNum;
  final int childNum;
  final int infantNum;
  final List<SearchFlightLeg> flights;
  final String searchId;
  final String language;
  final String currency;
  final String pos;
  final bool selectDirectFlightsOnly;

  FlightSearchCriteria({
    required this.flightType,
    required this.selectedFlightClass,
    required this.adultNum,
    required this.childNum,
    required this.infantNum,
    required this.flights,
    required this.searchId,
    required this.language,
    required this.currency,
    required this.pos,
    required this.selectDirectFlightsOnly,
  });

  factory FlightSearchCriteria.fromJson(Map<String, dynamic> json) {
    return FlightSearchCriteria(
      flightType: json['flightType'] ?? '',
      selectedFlightClass: json['selectedFlightClass'] ?? '',
      adultNum: json['adultNum'] ?? 1,
      childNum: json['childNum'] ?? 0,
      infantNum: json['infantNum'] ?? 0,
      flights: (json['flights'] as List?)?.map((f) => SearchFlightLeg.fromJson(f)).toList() ?? [],
      searchId: json['searchId'] ?? '',
      language: json['language'] ?? 'en',
      currency: json['currency'] ?? 'EGP',
      pos: json['pos'] ?? 'EG',
      selectDirectFlightsOnly: json['selectDirectFlightsOnly'] ?? false,
    );
  }
}

class SearchFlightLeg {
  final String departingFrom;
  final String arrivingTo;
  final String departingOnDate;

  SearchFlightLeg({
    required this.departingFrom,
    required this.arrivingTo,
    required this.departingOnDate,
  });

  factory SearchFlightLeg.fromJson(Map<String, dynamic> json) {
    return SearchFlightLeg(
      departingFrom: json['departingFrom'] ?? '',
      arrivingTo: json['arrivingTo'] ?? '',
      departingOnDate: json['departingOnDate'] ?? '',
    );
  }
}

class MostSearchedFlightsService {
  final Dio _dio = Dio();

  Future<List<MostSearchedFlight>> getCheapestFlights() async {
    try {
      final response = await _dio.get('https://flightsearch.bookingwep.com/api/GetCheapestFlights?resCount=5');
      if (response.statusCode == 200) {
        return (response.data as List).map((item) => MostSearchedFlight.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}
