import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';
import '../api/flight_search_api_service.dart';
import '../../models/global_models.dart';

class GlobalStateService extends ChangeNotifier {
  final FlightSearchApiService _apiService;
  final SharedPreferences _prefs;

  String _currentLanguage = 'en';
  CurrencyModel? _currentCurrency;
  List<CurrencyModel> _availableCurrencies = [];
  PointOfSaleModel? _pos;
  ThemeMode _themeMode = ThemeMode.system;
  bool _isLoading = false;

  GlobalStateService(this._apiService, this._prefs) {
    _loadSettings();
  }

  String get currentLanguage => _currentLanguage;
  CurrencyModel? get currentCurrency => _currentCurrency;
  List<CurrencyModel> get availableCurrencies => _availableCurrencies;
  PointOfSaleModel? get pos => _pos;
  ThemeMode get themeMode => _themeMode;
  bool get isLoading => _isLoading;

  Future<void> _loadSettings() async {
    _isLoading = true;
    notifyListeners();

    _currentLanguage = _prefs.getString('lang') ?? 'en';
    final savedCurrencyCode = _prefs.getString('currency') ?? 'EGP';

    // Load theme
    final themeIndex = _prefs.getInt('theme_mode') ?? 0;
    _themeMode = ThemeMode.values[themeIndex];

    // Fetch POS
    _pos = await _apiService.getPointOfSale();

    // Fetch Currencies based on POS currency or default to EGP/KWD
    final baseCurrency = _pos?.currency ?? 'KWD';
    _availableCurrencies = await _apiService.getCurrencies(baseCurrency);

    if (_availableCurrencies.isNotEmpty) {
      _currentCurrency = _availableCurrencies.firstWhere(
        (c) => c.currencyCode == savedCurrencyCode,
        orElse: () => _availableCurrencies.firstWhere(
          (c) => c.currencyCode == 'EGP',
          orElse: () => _availableCurrencies.firstWhere(
            (c) => c.currencyCode == baseCurrency,
            orElse: () => _availableCurrencies.first,
          ),
        ),
      );
    } else {
      // If API fails, set the provided EGP default
      _currentCurrency = CurrencyModel(
        id: 2026,
        currencyCode: 'EGP',
        currencyName: 'Egyptian Pound',
        isBaseCurrency: true,
        imageUrl: 'https://images.Travasky.com/Content/Currencies/EGP.JPG',
        rate: 1,
      );
      _availableCurrencies = [_currentCurrency!];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateLanguage(String langCode) async {
    if (_currentLanguage == langCode) return;
    
    _isLoading = true;
    _currentLanguage = langCode;
    notifyListeners();
    
    await _prefs.setString('lang', langCode);
    await Future.delayed(const Duration(milliseconds: 300));
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> setLanguage(BuildContext context, String langCode) async {
    if (context.mounted) {
      await EasyLocalization.of(context)!.setLocale(Locale(langCode));
    }
    await updateLanguage(langCode);
  }

  Future<void> updateCurrency(CurrencyModel currency) async {
    if (_currentCurrency?.currencyCode == currency.currencyCode) return;

    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));
    _currentCurrency = currency;
    await _prefs.setString('currency', currency.currencyCode);
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> setCurrency(CurrencyModel currency) async {
    await updateCurrency(currency);
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await _prefs.setInt('theme_mode', mode.index);
    notifyListeners();
  }

  // Implementation of ExchangePipe logic
  String formatPrice(double amount, {String? currencyCode}) {
    if (_currentCurrency == null) return '${amount.toStringAsFixed(2)} KWD';
    
    final targetCurrency = _currentCurrency!.currencyCode;

    // 1. If the amount is already in the selected currency, don't format with conversion
    if (currencyCode != null && currencyCode == targetCurrency) {
      return '${amount.toStringAsFixed(2)} $targetCurrency';
    }
    
    // 2. Special logic for EGP as requested: If currency is EGP, we often want to escape multiplying 
    // especially if the source currency wasn't specified (implying it's already in the target or base).
    if (targetCurrency == 'EGP' && (currencyCode == null || currencyCode == 'EGP')) {
      return '${amount.toStringAsFixed(2)} $targetCurrency';
    }

    // 3. If it's the base currency of the POS and matches, escape.
    if (_currentCurrency!.isBaseCurrency && amount > 0 && currencyCode == targetCurrency) {
       return '${amount.toStringAsFixed(2)} $targetCurrency';
    }

    // 4. Default: Convert from source currency to target currency.
    // We assume the amount is in the base currency (KWD) if currencyCode is null or empty.
    double baseAmount = amount;
    if (currencyCode != null && currencyCode.isNotEmpty) {
      final source = _availableCurrencies.firstWhere(
        (c) => c.currencyCode == currencyCode,
        orElse: () => CurrencyModel(id: 0, currencyCode: '', currencyName: '', isBaseCurrency: false, imageUrl: '', rate: 1.0),
      );
      if (source.currencyCode.isNotEmpty && source.rate > 0) {
        baseAmount = amount / source.rate;
      }
    }

    final convertedAmount = baseAmount * _currentCurrency!.rate;
    return '${convertedAmount.toStringAsFixed(2)} $targetCurrency';
  }

  double convertPrice(double amount, {String? currencyCode}) {
    if (_currentCurrency == null) return amount;
    
    if (currencyCode != null && currencyCode == _currentCurrency!.currencyCode) {
      return amount;
    }

    double baseAmount = amount;
    if (currencyCode != null && currencyCode.isNotEmpty) {
      final source = _availableCurrencies.firstWhere(
        (c) => c.currencyCode == currencyCode,
        orElse: () => CurrencyModel(id: 0, currencyCode: '', currencyName: '', isBaseCurrency: false, imageUrl: '', rate: 1.0),
      );
      if (source.currencyCode.isNotEmpty && source.rate > 0) {
        baseAmount = amount / source.rate;
      }
    }

    return baseAmount * _currentCurrency!.rate;
  }
}
