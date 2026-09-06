class SearchFlightModule {
  final String lan;
  final String currency;
  final String pointOfReservation;
  final String flightType;
  final String flightsInfo;
  final String passengers;
  final String cClass;
  final String searchId;
  final bool showDirect;
  final String preferredAirLine;
  final String destinationType;

  SearchFlightModule({
    required this.lan,
    required this.currency,
    required this.pointOfReservation,
    required this.flightType,
    required this.flightsInfo,
    required this.passengers,
    required this.cClass,
    required this.searchId,
    required this.showDirect,
    required this.preferredAirLine,
    required this.destinationType,
  });
}

class SearchResultException {
  final String code;
  final String exceptionMessage;

  SearchResultException({required this.code, required this.exceptionMessage});

  factory SearchResultException.fromJson(Map<String, dynamic> json) {
    return SearchResultException(
      code: json['code']?.toString() ?? '',
      exceptionMessage: json['exceptionMessage']?.toString() ?? '',
    );
  }
}
