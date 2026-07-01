class CurrencyModel {
  final int id;
  final String currencyCode;
  final String currencyName;
  final bool isBaseCurrency;
  final String imageUrl;
  final double rate;

  CurrencyModel({
    required this.id,
    required this.currencyCode,
    required this.currencyName,
    required this.isBaseCurrency,
    required this.imageUrl,
    required this.rate,
  });

  factory CurrencyModel.fromJson(Map<String, dynamic> json) {
    return CurrencyModel(
      id: json['ID'] ?? 0,
      currencyCode: json['Currency_Code'] ?? '',
      currencyName: json['Currency_Name'] ?? '',
      isBaseCurrency: json['Is_Base_Currency'] == true || json['Is_Base_Currency'] == 'true',
      imageUrl: json['Image_Url'] ?? '',
      rate: (json['rate'] ?? 1.0).toDouble(),
    );
  }
}

class PointOfSaleModel {
  final String? ip;
  final String? city;
  final String? country;
  final String? countryName;
  final String? currency;

  PointOfSaleModel({
    this.ip,
    this.city,
    this.country,
    this.countryName,
    this.currency,
  });

  factory PointOfSaleModel.fromJson(Map<String, dynamic> json) {
    return PointOfSaleModel(
      ip: json['ip'],
      city: json['city'],
      country: json['country'],
      countryName: json['country_name'],
      currency: json['currency'],
    );
  }
}
