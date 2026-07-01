import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/api/auth_api_service.dart';
import 'core/api/flight_search_api_service.dart';
import 'core/routes/app_router.dart';
import 'core/services/auth_state_service.dart';
import 'core/services/flight_search_state_service.dart';
import 'core/api/flight_result_api_service.dart';
import 'core/services/flight_result_state_service.dart';
import 'core/api/flight_checkout_api_service.dart';
import 'core/services/flight_checkout_state_service.dart';
import 'core/services/global_state_service.dart';
import 'core/theme/app_theme.dart';

void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: Locale(prefs.getString('lang') ?? 'en'),
      useOnlyLangCode: true,
      child: MultiProvider(
        providers: [
          Provider<SharedPreferences>.value(value: prefs),
          Provider<ApiClient>(create: (_) => ApiClient()),
          ProxyProvider<ApiClient, AuthApiService>(
            update: (context, apiClient, previous) => AuthApiService(apiClient),
          ),
          ProxyProvider<ApiClient, FlightSearchApiService>(
            update: (context, apiClient, previous) =>
                FlightSearchApiService(apiClient),
          ),
          ProxyProvider<ApiClient, FlightResultApiService>(
            update: (context, apiClient, previous) =>
                FlightResultApiService(apiClient),
          ),
          ChangeNotifierProxyProvider2<
            FlightSearchApiService,
            SharedPreferences,
            GlobalStateService
          >(
            create: (context) => GlobalStateService(
              Provider.of<FlightSearchApiService>(context, listen: false),
              Provider.of<SharedPreferences>(context, listen: false),
            ),
            update: (context, apiService, prefs, previous) =>
                previous ?? GlobalStateService(apiService, prefs),
          ),
          ChangeNotifierProxyProvider<AuthApiService, AuthStateService>(
            create: (context) => AuthStateService(
              Provider.of<AuthApiService>(context, listen: false),
            ),
            update: (context, authApiService, previous) =>
                previous ?? AuthStateService(authApiService),
          ),
          ChangeNotifierProxyProvider2<
            FlightSearchApiService,
            GlobalStateService,
            FlightSearchStateService
          >(
            create: (context) => FlightSearchStateService(
              Provider.of<FlightSearchApiService>(context, listen: false),
            ),
            update: (context, apiService, globalState, previous) {
              final service = previous ?? FlightSearchStateService(apiService);
              service.refreshLanguage(globalState.currentLanguage);
              return service;
            },
          ),
          ChangeNotifierProxyProvider3<
            FlightResultApiService,
            FlightSearchStateService,
            GlobalStateService,
            FlightResultStateService
          >(
            create: (context) => FlightResultStateService(
              Provider.of<FlightResultApiService>(context, listen: false),
              Provider.of<FlightSearchStateService>(context, listen: false),
              Provider.of<GlobalStateService>(context, listen: false),
            ),
            update: (context, apiService, searchState, globalState, previous) =>
                previous ??
                FlightResultStateService(apiService, searchState, globalState),
          ),
          ProxyProvider<ApiClient, FlightCheckoutApiService>(
            update: (context, apiClient, previous) =>
                FlightCheckoutApiService(apiClient),
          ),
          ChangeNotifierProxyProvider<
            FlightCheckoutApiService,
            FlightCheckoutStateService
          >(
            create: (context) => FlightCheckoutStateService(
              Provider.of<FlightCheckoutApiService>(context, listen: false),
            ),
            update: (context, apiService, previous) =>
                previous ?? FlightCheckoutStateService(apiService),
          ),
        ],
        child: FlyToAllApp(),
      ),
    ),
  );
}

class FlyToAllApp extends StatelessWidget {
  const FlyToAllApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GlobalStateService>(
      builder: (context, globalState, child) {
        return MaterialApp.router(
          key: ValueKey(
            '${context.locale.languageCode}_${globalState.currentLanguage}',
          ),
          title: 'FlyToAll Mobile',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: globalState.themeMode,
          routerConfig: AppRouter.router,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
        );
      },
    );
  }
}
