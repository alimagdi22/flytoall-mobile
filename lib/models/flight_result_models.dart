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

class FlightSearchResult {
  final String status;
  final SearchResultException? searchResultException;
  final List<dynamic> airlines;
  final List<AirItinerary> airItineraries;
  final SearchCriteria? searchCriteria;
  final List<String> cabinClasses;

  FlightSearchResult({
    required this.status,
    this.searchResultException,
    required this.airlines,
    required this.airItineraries,
    this.searchCriteria,
    required this.cabinClasses,
  });

  factory FlightSearchResult.fromJson(Map<String, dynamic> json) {
    return FlightSearchResult(
      status: json['status'] ?? '',
      searchResultException: json['searchResultException'] != null
          ? SearchResultException.fromJson(json['searchResultException'])
          : null,
      airlines: json['airlines'] ?? [],
      airItineraries: (json['airItineraries'] as List?)
              ?.map((i) => AirItinerary.fromJson(i))
              .toList() ??
          [],
      searchCriteria: json['searchCriteria'] != null
          ? SearchCriteria.fromJson(json['searchCriteria'])
          : null,
      cabinClasses: (json['cabinClasses'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }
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

class AirItinerary {
  final String? otaName;
  final String? providerLogo;
  final String? flightSignature;
  final num? overNight;
  final num? stopsTime;
  final num experiance;
  final String? referralLink;
  final int sequenceNum;
  final String pKey;
  final String pcc;
  final bool isRefundable;
  final ItinTotalFare itinTotalFare;
  final num totalDuration;
  final String deptDate;
  final String arrivalDate;
  final String cabinClass;
  final String flightType;
  final AllJourney allJourney;
  final List<BaggageInformation> baggageInformation;
  final List<PassengerFareBreakDownDTO> passengerFareBreakDownDTOs;
  final SearchCriteria? searchCriteria;

  AirItinerary({
    this.otaName,
    this.providerLogo,
    this.flightSignature,
    this.overNight,
    this.stopsTime,
    required this.experiance,
    this.referralLink,
    required this.sequenceNum,
    required this.pKey,
    required this.pcc,
    required this.isRefundable,
    required this.itinTotalFare,
    required this.totalDuration,
    required this.deptDate,
    required this.arrivalDate,
    required this.cabinClass,
    required this.flightType,
    required this.allJourney,
    required this.baggageInformation,
    required this.passengerFareBreakDownDTOs,
    this.searchCriteria,
  });

  AirItinerary copyWith({SearchCriteria? searchCriteria}) {
    return AirItinerary(
      otaName: otaName,
      providerLogo: providerLogo,
      flightSignature: flightSignature,
      overNight: overNight,
      stopsTime: stopsTime,
      experiance: experiance,
      referralLink: referralLink,
      sequenceNum: sequenceNum,
      pKey: pKey,
      pcc: pcc,
      isRefundable: isRefundable,
      itinTotalFare: itinTotalFare,
      totalDuration: totalDuration,
      deptDate: deptDate,
      arrivalDate: arrivalDate,
      cabinClass: cabinClass,
      flightType: flightType,
      allJourney: allJourney,
      baggageInformation: baggageInformation,
      passengerFareBreakDownDTOs: passengerFareBreakDownDTOs,
      searchCriteria: searchCriteria ?? this.searchCriteria,
    );
  }

  factory AirItinerary.fromJson(Map<String, dynamic> json) {
    return AirItinerary(
      otaName: json['otaName'],
      providerLogo: json['providerLogo'],
      flightSignature: json['flightSignature'],
      overNight: json['overNight'],
      stopsTime: json['stopsTime'],
      experiance: json['experiance'] ?? 0,
      referralLink: json['referralLink'],
      sequenceNum: json['sequenceNum'] ?? json['sequenceNumber'] ?? 0,
      pKey: json['pKey']?.toString() ?? json['providerKey']?.toString() ?? json['pkey']?.toString() ?? '',
      pcc: json['pcc']?.toString() ?? json['sCode']?.toString() ?? json['providerPCC']?.toString() ?? '',
      isRefundable: json['isRefundable'] ?? false,
      itinTotalFare: ItinTotalFare.fromJson(json['itinTotalFare'] ?? {}),
      totalDuration: json['totalDuration'] ?? 0,
      deptDate: json['deptDate'] ?? '',
      arrivalDate: json['arrivalDate'] ?? '',
      cabinClass: json['cabinClass'] ?? '',
      flightType: json['flightType'] ?? '',
      allJourney: AllJourney.fromJson(json['allJourney'] ?? {}),
      baggageInformation: (json['baggageInformation'] as List?)
              ?.map((b) => BaggageInformation.fromJson(b))
              .toList() ??
          [],
      passengerFareBreakDownDTOs: (json['passengerFareBreakDownDTOs'] as List?)
              ?.map((p) => PassengerFareBreakDownDTO.fromJson(p))
              .toList() ??
          [],
      searchCriteria: json['searchCriteria'] != null
          ? SearchCriteria.fromJson(json['searchCriteria'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'otaName': otaName,
      'providerLogo': providerLogo,
      'flightSignature': flightSignature,
      'overNight': overNight,
      'stopsTime': stopsTime,
      'experiance': experiance,
      'referralLink': referralLink,
      'sequenceNum': sequenceNum,
      'pKey': pKey,
      'pcc': pcc,
      'isRefundable': isRefundable,
      'itinTotalFare': itinTotalFare.toJson(),
      'totalDuration': totalDuration,
      'deptDate': deptDate,
      'arrivalDate': arrivalDate,
      'cabinClass': cabinClass,
      'flightType': flightType,
      'allJourney': allJourney.toJson(),
      'baggageInformation': baggageInformation.map((e) => e.toJson()).toList(),
      'passengerFareBreakDownDTOs': passengerFareBreakDownDTOs.map((e) => e.toJson()).toList(),
    };
  }
}

class BaggageInformation {
  final String baggage;
  final String? childBaggage;
  final String? infantBaggage;
  final String? airlineName;
  final String? deptCity;
  final String? landCity;
  final String? flightNum;

  BaggageInformation({
    required this.baggage,
    this.childBaggage,
    this.infantBaggage,
    this.airlineName,
    this.deptCity,
    this.landCity,
    this.flightNum,
  });

  factory BaggageInformation.fromJson(Map<String, dynamic> json) {
    return BaggageInformation(
      baggage: json['baggage']?.toString() ?? '0 Piece',
      childBaggage: json['childBaggage']?.toString(),
      infantBaggage: json['infantBaggage']?.toString(),
      airlineName: json['airlineName']?.toString(),
      deptCity: json['deptCity']?.toString(),
      landCity: json['landCity']?.toString(),
      flightNum: json['flightNum']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'baggage': baggage,
      'childBaggage': childBaggage,
      'infantBaggage': infantBaggage,
      'airlineName': airlineName,
      'deptCity': deptCity,
      'landCity': landCity,
      'flightNum': flightNum,
    };
  }
}

class ItinTotalFare {
  final num amount;
  final num fareAmount;
  final String? promoCode;
  final num promoDiscount;
  final String currencyCode;
  final num totalTaxes;
  final num? dValue;
  final num? mValue;

  ItinTotalFare({
    required this.amount,
    required this.fareAmount,
    this.promoCode,
    required this.promoDiscount,
    required this.currencyCode,
    required this.totalTaxes,
    this.dValue,
    this.mValue,
  });

  factory ItinTotalFare.fromJson(Map<String, dynamic> json) {
    return ItinTotalFare(
      amount: json['amount'] ?? 0,
      fareAmount: json['fareAmount'] ?? 0,
      promoCode: json['promoCode'],
      promoDiscount: json['promoDiscount'] ?? 0,
      currencyCode: json['currencyCode'] ?? '',
      totalTaxes: json['totalTaxes'] ?? 0,
      dValue: json['dValue'],
      mValue: json['mValue'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'fareAmount': fareAmount,
      'promoCode': promoCode,
      'promoDiscount': promoDiscount,
      'currencyCode': currencyCode,
      'totalTaxes': totalTaxes,
    };
  }
}

class AllJourney {
  final List<Flight> flights;

  AllJourney({required this.flights});

  factory AllJourney.fromJson(Map<String, dynamic> json) {
    return AllJourney(
      flights: (json['flights'] as List?)
              ?.map((i) => Flight.fromJson(i))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'flights': flights.map((e) => e.toJson()).toList(),
    };
  }
}

class Flight {
  final List<FlightDTO> flightDTO;
  final AirlineInfo flightAirline;
  final num elapsedTime;
  final int stopsNum;

  Flight({
    required this.flightDTO,
    required this.flightAirline,
    required this.elapsedTime,
    required this.stopsNum,
  });

  factory Flight.fromJson(Map<String, dynamic> json) {
    return Flight(
      flightDTO: (json['flightDTO'] as List?)
              ?.map((i) => FlightDTO.fromJson(i))
              .toList() ??
          [],
      flightAirline: AirlineInfo.fromJson(json['flightAirline'] ?? {}),
      elapsedTime: json['elapsedTime'] ?? 0,
      stopsNum: json['stopsNum'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'flightDTO': flightDTO.map((e) => e.toJson()).toList(),
      'flightAirline': flightAirline.toJson(),
      'elapsedTime': elapsedTime,
      'stopsNum': stopsNum,
    };
  }
}

class FlightDTO {
  final num departureOffset;
  final num arrivalOffset;
  final bool isStopSegment;
  final String deptTime;
  final String landTime;
  final String departureDate;
  final String arrivalDate;
  final AirlineInfo flightAirline;
  final AirlineInfo operatedAirline;
  final num durationPerLeg;
  final AirportInfo departureTerminalAirport;
  final AirportInfo arrivalTerminalAirport;
  final String transitTime;
  final FlightInfo? flightInfo;

  FlightDTO({
    required this.departureOffset,
    required this.arrivalOffset,
    required this.isStopSegment,
    required this.deptTime,
    required this.landTime,
    required this.departureDate,
    required this.arrivalDate,
    required this.flightAirline,
    required this.operatedAirline,
    required this.durationPerLeg,
    required this.departureTerminalAirport,
    required this.arrivalTerminalAirport,
    required this.transitTime,
    this.flightInfo,
  });

  factory FlightDTO.fromJson(Map<String, dynamic> json) {
    return FlightDTO(
      departureOffset: json['departureOffset'] ?? 0,
      arrivalOffset: json['arrivalOffset'] ?? 0,
      isStopSegment: json['isStopSegment'] ?? false,
      deptTime: json['deptTime'] ?? '',
      landTime: json['landTime'] ?? '',
      departureDate: json['departureDate'] ?? '',
      arrivalDate: json['arrivalDate'] ?? '',
      flightAirline: AirlineInfo.fromJson(json['flightAirline'] ?? {}),
      operatedAirline: AirlineInfo.fromJson(json['operatedAirline'] ?? {}),
      durationPerLeg: json['durationPerLeg'] ?? 0,
      departureTerminalAirport:
          AirportInfo.fromJson(json['departureTerminalAirport'] ?? {}),
      arrivalTerminalAirport:
          AirportInfo.fromJson(json['arrivalTerminalAirport'] ?? {}),
      transitTime: json['transitTime'] ?? '',
      flightInfo: json['flightInfo'] != null ? FlightInfo.fromJson(json['flightInfo']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'departureOffset': departureOffset,
      'arrivalOffset': arrivalOffset,
      'isStopSegment': isStopSegment,
      'deptTime': deptTime,
      'landTime': landTime,
      'departureDate': departureDate,
      'arrivalDate': arrivalDate,
      'flightAirline': flightAirline.toJson(),
      'operatedAirline': operatedAirline.toJson(),
      'durationPerLeg': durationPerLeg,
      'departureTerminalAirport': departureTerminalAirport.toJson(),
      'arrivalTerminalAirport': arrivalTerminalAirport.toJson(),
      'transitTime': transitTime,
      'flightInfo': flightInfo?.toJson(),
    };
  }
}

class FlightInfo {
  final String flightNumber;
  final String equipmentNumber;
  final String mealCode;
  final String? bookingCode;
  final String cabinClass;

  FlightInfo({
    required this.flightNumber,
    required this.equipmentNumber,
    required this.mealCode,
    this.bookingCode,
    required this.cabinClass,
  });

  factory FlightInfo.fromJson(Map<String, dynamic> json) {
    return FlightInfo(
      flightNumber: json['flightNumber']?.toString() ?? '',
      equipmentNumber: json['equipmentNumber']?.toString() ?? '',
      mealCode: json['mealCode']?.toString() ?? '',
      bookingCode: json['bookingCode']?.toString(),
      cabinClass: json['cabinClass']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'flightNumber': flightNumber,
      'equipmentNumber': equipmentNumber,
      'mealCode': mealCode,
      'bookingCode': bookingCode,
      'cabinClass': cabinClass,
    };
  }
}

class AirlineInfo {
  final String airlineCode;
  final String airlineName;
  final String airlineLogo;
  final bool passportDetailsRequired;

  AirlineInfo({
    required this.airlineCode,
    required this.airlineName,
    required this.airlineLogo,
    this.passportDetailsRequired = false,
  });

  factory AirlineInfo.fromJson(Map<String, dynamic> json) {
    return AirlineInfo(
      airlineCode: json['airlineCode'] ?? '',
      airlineName: json['airlineName'] ?? '',
      airlineLogo: json['airlineLogo'] ?? '',
      passportDetailsRequired: json['passportDetailsRequired'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'airlineCode': airlineCode,
      'airlineName': airlineName,
      'airlineLogo': airlineLogo,
      'passportDetailsRequired': passportDetailsRequired,
    };
  }
}

class AirportInfo {
  final String airportCode;
  final String airportName;
  final String cityName;
  final String cityCode;
  final String countryCode;
  final String countryName;
  final String terminal;

  AirportInfo({
    required this.airportCode,
    required this.airportName,
    required this.cityName,
    required this.cityCode,
    required this.countryCode,
    required this.countryName,
    required this.terminal,
  });

  factory AirportInfo.fromJson(Map<String, dynamic> json) {
    return AirportInfo(
      airportCode: json['airportCode'] ?? '',
      airportName: json['airportName'] ?? '',
      cityName: json['cityName'] ?? '',
      cityCode: json['cityCode'] ?? '',
      countryCode: json['countryCode'] ?? '',
      countryName: json['countryName'] ?? '',
      terminal: json['terminal']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'airportCode': airportCode,
      'airportName': airportName,
      'cityName': cityName,
      'cityCode': cityCode,
      'countryCode': countryCode,
      'countryName': countryName,
      'terminal': terminal,
    };
  }
}

class SearchCriteria {
  final String searchId;
  final String flightType;
  final String pos;
  final String currency;
  final String language;
  final int adultNum;
  final int childNum;
  final int infantNum;
  final int totalPassengersNum;
  final bool selectDirectFlightsOnly;
  final List<IFlightSearch> flights;

  SearchCriteria({
    required this.searchId,
    required this.flightType,
    required this.pos,
    required this.currency,
    required this.language,
    required this.adultNum,
    required this.childNum,
    required this.infantNum,
    required this.totalPassengersNum,
    required this.selectDirectFlightsOnly,
    required this.flights,
  });

  factory SearchCriteria.fromJson(Map<String, dynamic> json) {
    return SearchCriteria(
      searchId: json['searchId'] ?? '',
      flightType: json['flightType'] ?? '',
      pos: json['pos'] ?? '',
      currency: json['currency'] ?? '',
      language: json['language'] ?? '',
      adultNum: json['adultNum'] ?? 0,
      childNum: json['childNum'] ?? 0,
      infantNum: json['infantNum'] ?? 0,
      totalPassengersNum: json['totalPassengersNum'] ?? 0,
      selectDirectFlightsOnly: json['selectDirectFlightsOnly'] ?? false,
      flights: (json['flights'] as List?)?.map((f) => IFlightSearch.fromJson(f)).toList() ?? [],
    );
  }
}

class IFlightSearch {
  final String departingFrom;
  final String arrivingTo;
  final String departingOnDate;

  IFlightSearch({
    required this.departingFrom,
    required this.arrivingTo,
    required this.departingOnDate,
  });

  factory IFlightSearch.fromJson(Map<String, dynamic> json) {
    return IFlightSearch(
      departingFrom: json['departingFrom'] ?? '',
      arrivingTo: json['arrivingTo'] ?? '',
      departingOnDate: json['departingOnDate'] ?? '',
    );
  }
}

class PassengerFareBreakDownDTO {
  final int passengerQuantity;
  final String passengerType;
  final List<IFlightFareDTO> flightFaresDTOs;
  final List<Penalty> cancelPenaltyDTOs;
  final List<Penalty> changePenaltyDTOs;

  PassengerFareBreakDownDTO({
    required this.passengerQuantity,
    required this.passengerType,
    required this.flightFaresDTOs,
    required this.cancelPenaltyDTOs,
    required this.changePenaltyDTOs,
  });

  factory PassengerFareBreakDownDTO.fromJson(Map<String, dynamic> json) {
    return PassengerFareBreakDownDTO(
      passengerQuantity: json['passengerQuantity'] ?? 0,
      passengerType: json['passengerType'] ?? '',
      flightFaresDTOs: (json['flightFaresDTOs'] as List?)
              ?.map((f) => IFlightFareDTO.fromJson(f))
              .toList() ??
          [],
      cancelPenaltyDTOs: (json['cancelPenaltyDTOs'] as List?)
              ?.map((p) => Penalty.fromJson(p))
              .toList() ??
          [],
      changePenaltyDTOs: (json['changePenaltyDTOs'] as List?)
              ?.map((p) => Penalty.fromJson(p))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'passengerQuantity': passengerQuantity,
      'passengerType': passengerType,
      'flightFaresDTOs': flightFaresDTOs.map((e) => e.toJson()).toList(),
      'cancelPenaltyDTOs': cancelPenaltyDTOs.map((e) => e.toJson()).toList(),
      'changePenaltyDTOs': changePenaltyDTOs.map((e) => e.toJson()).toList(),
    };
  }
}

class Penalty {
  final num price;
  final String currency;
  final num percentage;
  final bool percentageApplied;
  final String sector;
  final String? time;

  Penalty({
    required this.price,
    required this.currency,
    required this.percentage,
    required this.percentageApplied,
    required this.sector,
    this.time,
  });

  factory Penalty.fromJson(Map<String, dynamic> json) {
    return Penalty(
      price: json['price'] ?? json['curency'] ?? 0, // Typo in API "curency" for price sometimes? Wait, "curency" is currency.
      currency: json['currency'] ?? json['curency'] ?? '',
      percentage: json['percentage'] ?? 0,
      percentageApplied: json['percentageApplied'] ?? false,
      sector: json['sector'] ?? '',
      time: json['time']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'price': price,
      'currency': currency,
      'percentage': percentage,
      'percentageApplied': percentageApplied,
      'sector': sector,
      'time': time,
    };
  }
}

class IFlightFareDTO {
  final num fareAmount;
  final String fareType;
  final String currencyCode;

  IFlightFareDTO({
    required this.fareAmount,
    required this.fareType,
    required this.currencyCode,
  });

  factory IFlightFareDTO.fromJson(Map<String, dynamic> json) {
    return IFlightFareDTO(
      fareAmount: json['fareAmount'] ?? 0,
      fareType: json['fareType'] ?? '',
      currencyCode: json['currencyCode'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fareAmount': fareAmount,
      'fareType': fareType,
      'currencyCode': currencyCode,
    };
  }
}

// Branded Fares Models

class FlightSearchResponse {
  final String status;
  final String errorMessage;
  final List<Brand> brands;
  final String flightType;

  FlightSearchResponse({
    required this.status,
    required this.errorMessage,
    required this.brands,
    required this.flightType,
  });

  factory FlightSearchResponse.fromJson(Map<String, dynamic> json) {
    return FlightSearchResponse(
      status: json['status'] ?? '',
      errorMessage: json['errorMessage'] ?? '',
      brands: (json['brands'] as List?)?.map((b) => Brand.fromJson(b)).toList() ?? [],
      flightType: json['flightType'] ?? '',
    );
  }
}

class Brand {
  final String brandName;
  final String brandId;
  final int sequenceNumber;
  final String cabinClasse;
  final List<BaggageAllowance>? baggageAllowances;
  final List<IFlightFareDTO> brandedFaresDTOs;
  final ItinTotalFare itinTotalFare;
  final List<PassengerFareBreakDownDTO> passengerFareBreakDowns;

  Brand({
    required this.brandName,
    required this.brandId,
    required this.sequenceNumber,
    required this.cabinClasse,
    this.baggageAllowances,
    required this.brandedFaresDTOs,
    required this.itinTotalFare,
    required this.passengerFareBreakDowns,
  });

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      brandName: json['brandName'] ?? '',
      brandId: json['brandId']?.toString() ?? '',
      sequenceNumber: json['sequenceNumber'] ?? 0,
      cabinClasse: json['cabinClasse'] ?? '',
      baggageAllowances: (json['baggageAllowances'] as List?)
          ?.map((b) => BaggageAllowance.fromJson(b))
          .toList(),
      brandedFaresDTOs: (json['brandedFaresDTOs'] as List?)
              ?.map((f) => IFlightFareDTO.fromJson(f))
              .toList() ??
          [],
      itinTotalFare: ItinTotalFare.fromJson(json['itinTotalFare'] ?? {}),
      passengerFareBreakDowns: (json['passengerFareBreakDowns'] as List?)
              ?.map((p) => PassengerFareBreakDownDTO.fromJson(p))
              .toList() ??
          [],
    );
  }
}

class BaggageAllowance {
  final String paxType;
  final List<BaggageAllowanceDetail> baggageAllowanceDetails;

  BaggageAllowance({
    required this.paxType,
    required this.baggageAllowanceDetails,
  });

  factory BaggageAllowance.fromJson(Map<String, dynamic> json) {
    return BaggageAllowance(
      paxType: json['paxType'] ?? '',
      baggageAllowanceDetails: (json['baggageAllowanceDetails'] as List?)
              ?.map((d) => BaggageAllowanceDetail.fromJson(d))
              .toList() ??
          [],
    );
  }
}

class BaggageAllowanceDetail {
  final String baggage;
  final String flightRoute;
  final BaggageAllowanceInfo? baggageAllowanceInfo;

  BaggageAllowanceDetail({
    required this.baggage,
    required this.flightRoute,
    this.baggageAllowanceInfo,
  });

  factory BaggageAllowanceDetail.fromJson(Map<String, dynamic> json) {
    return BaggageAllowanceDetail(
      baggage: json['baggage'] ?? '',
      flightRoute: json['flightRoute'] ?? '',
      baggageAllowanceInfo: json['baggageAllowanceInfo'] != null
          ? BaggageAllowanceInfo.fromJson(json['baggageAllowanceInfo'])
          : null,
    );
  }
}

class BaggageAllowanceInfo {
  final String unit;
  final String size;
  final String? dimensions;
  final int? numberOfPeices; // Seen in Angular logic

  BaggageAllowanceInfo({
    required this.unit,
    required this.size,
    this.dimensions,
    this.numberOfPeices,
  });

  factory BaggageAllowanceInfo.fromJson(Map<String, dynamic> json) {
    return BaggageAllowanceInfo(
      unit: json['unit'] ?? '',
      size: json['size']?.toString() ?? '',
      dimensions: json['dimensions'],
      numberOfPeices: json['numberOfPeices'],
    );
  }
}

class FareRulesResponse {
  final String errorMessage;
  final List<FareRuleSet> fares;
  final List<BaggageAllowance>? baggageAllowances;

  FareRulesResponse({
    required this.errorMessage,
    required this.fares,
    this.baggageAllowances,
  });

  factory FareRulesResponse.fromJson(Map<String, dynamic> json) {
    return FareRulesResponse(
      errorMessage: json['errorMessage'] ?? '',
      fares: (json['fares'] as List?)
              ?.map((f) => FareRuleSet.fromJson(f))
              .toList() ??
          [],
      baggageAllowances: (json['baggageAllowances'] as List?)
          ?.map((b) => BaggageAllowance.fromJson(b))
          .toList(),
    );
  }
}

class FareRuleSet {
  final String departureCountry;
  final String arrivalCountry;
  final List<FareRule> adtRules;
  final List<FareRule> cnnRules;
  final List<FareRule> infRules;

  FareRuleSet({
    required this.departureCountry,
    required this.arrivalCountry,
    required this.adtRules,
    required this.cnnRules,
    required this.infRules,
  });

  factory FareRuleSet.fromJson(Map<String, dynamic> json) {
    return FareRuleSet(
      departureCountry: json['departureCountry'] ?? '',
      arrivalCountry: json['arrivalCountry'] ?? '',
      adtRules: (json['adtRules'] as List?)
              ?.map((r) => FareRule.fromJson(r))
              .toList() ??
          [],
      cnnRules: (json['cnnRules'] as List?)
              ?.map((r) => FareRule.fromJson(r))
              .toList() ??
          [],
      infRules: (json['infRules'] as List?)
              ?.map((r) => FareRule.fromJson(r))
              .toList() ??
          [],
    );
  }
}

class FareRule {
  final String fareRule;
  final String title;

  FareRule({required this.fareRule, required this.title});

  factory FareRule.fromJson(Map<String, dynamic> json) {
    return FareRule(
      fareRule: json['fareRule'] ?? '',
      title: json['title'] ?? '',
    );
  }
}

// Selected Flight response model
class SelectedFlightResponse {
  final AirItinerary? airItineraryDTO;
  final String status;
  final String errorMessage;
  final SearchCriteria searchCriteria;
  final bool passportDetailsRequired;
  final String pcc;

  SelectedFlightResponse({
    this.airItineraryDTO,
    required this.status,
    required this.errorMessage,
    required this.searchCriteria,
    required this.passportDetailsRequired,
    required this.pcc,
  });

  factory SelectedFlightResponse.fromJson(Map<String, dynamic> json) {
    final airItineraryData = json['airItineraryDTO'] ?? json['airItinerary'] ?? json['airItineraryListDTO'];
    return SelectedFlightResponse(
      airItineraryDTO: airItineraryData != null
          ? AirItinerary.fromJson(airItineraryData)
          : null,
      status: json['status'] ?? '',
      errorMessage: json['errorMessage'] ?? '',
      searchCriteria: SearchCriteria.fromJson(json['searchCriteria'] ?? {}),
      passportDetailsRequired: json['passportDetailsRequired'] ?? false,
      pcc: json['pcc']?.toString() ?? '',
    );
  }
}

// Offline Services Models
class FlightOfflineService {
  final String currency;
  final num servicePrice;
  final String serviceCode;
  final String serviceName;
  final String serviceNameAr;
  final String? serviceType;
  final bool recommended;
  final bool perPassenger;
  final List<FlightOfflineService>? subServices;

  FlightOfflineService({
    required this.currency,
    required this.servicePrice,
    required this.serviceCode,
    required this.serviceName,
    required this.serviceNameAr,
    this.serviceType,
    required this.recommended,
    required this.perPassenger,
    this.subServices,
  });

  factory FlightOfflineService.fromJson(Map<String, dynamic> json) {
    return FlightOfflineService(
      currency: json['currency'] ?? '',
      servicePrice: json['servicePrice'] ?? 0,
      serviceCode: json['serviceCode'] ?? '',
      serviceName: json['serviceName'] ?? '',
      serviceNameAr: json['serviceNameAr'] ?? '',
      serviceType: json['serviceType'],
      recommended: json['recommended'] ?? false,
      perPassenger: json['perPassenger'] ?? false,
      subServices: (json['subServices'] as List?)
          ?.map((s) => FlightOfflineService.fromJson(s))
          .toList(),
    );
  }
}

// Payment Gateway Models
class MergedGate {
  final num amount;
  final String currency;
  final String paymentMethod;
  final String cardImg;
  final String gatewayType;

  MergedGate({
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    required this.cardImg,
    required this.gatewayType,
  });

  factory MergedGate.fromJson(Map<String, dynamic> json) {
    return MergedGate(
      amount: json['Amount'] ?? 0,
      currency: json['Currency'] ?? '',
      paymentMethod: json['PaymentMethod'] ?? '',
      cardImg: json['cardImg'] ?? '',
      gatewayType: json['GatewayType'] ?? '',
    );
  }
}

class PaymentDataResponse {
  final int status;
  final String message;
  final PaymentResult? paymentResult;

  PaymentDataResponse({
    required this.status,
    required this.message,
    this.paymentResult,
  });

  factory PaymentDataResponse.fromJson(Map<String, dynamic> json) {
    return PaymentDataResponse(
      status: json['Status'] ?? 0,
      message: json['Message'] ?? '',
      paymentResult: json['paymentResult'] != null
          ? PaymentResult.fromJson(json['paymentResult'])
          : null,
    );
  }
}

class PaymentResult {
  final String hgNumber;
  final String hgToken;
  final String redirectUrl;

  PaymentResult({
    required this.hgNumber,
    required this.hgToken,
    required this.redirectUrl,
  });

  factory PaymentResult.fromJson(Map<String, dynamic> json) {
    return PaymentResult(
      hgNumber: json['HGNumber'] ?? '',
      hgToken: json['HGToken'] ?? '',
      redirectUrl: json['RedirectUrl'] ?? '',
    );
  }
}

class Country {
  final String pseudoCountryCode;
  final String countryName;
  final String? regionName;
  final dynamic phoneCode;

  Country({
    required this.pseudoCountryCode,
    required this.countryName,
    this.regionName,
    this.phoneCode,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      pseudoCountryCode: json['pseudoCountryCode'] ?? '',
      countryName: json['countryName'] ?? '',
      regionName: json['regionName'],
      phoneCode: json['phoneCode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pseudoCountryCode': pseudoCountryCode,
      'countryName': countryName,
      'regionName': regionName,
      'phoneCode': phoneCode,
    };
  }
}

class FlightResultsPollingResponse {
  final FlightSearchResult? airItineraryListDTO;
  final String searchId;
  final String status;
  final int totalProviders;
  final int completedProviders;
  final int failedProviders;
  final bool isCompleted;
  final SearchResultException? searchResultException;

  FlightResultsPollingResponse({
    this.airItineraryListDTO,
    required this.searchId,
    required this.status,
    required this.totalProviders,
    required this.completedProviders,
    required this.failedProviders,
    required this.isCompleted,
    this.searchResultException,
  });

  factory FlightResultsPollingResponse.fromJson(Map<String, dynamic> json) {
    return FlightResultsPollingResponse(
      airItineraryListDTO: json['airItineraryListDTO'] != null
          ? FlightSearchResult.fromJson(json['airItineraryListDTO'])
          : null,
      searchId: json['searchId'] ?? '',
      status: json['status'] ?? '',
      totalProviders: json['totalProviders'] ?? 0,
      completedProviders: json['completedProviders'] ?? 0,
      failedProviders: json['failedProviders'] ?? 0,
      isCompleted: json['isCompleted'] ?? false,
      searchResultException: json['searchResultException'] != null
          ? SearchResultException.fromJson(json['searchResultException'])
          : null,
    );
  }
}
