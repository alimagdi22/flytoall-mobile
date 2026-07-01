import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/profile_screen.dart';
import '../../features/auth/otp_screen.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/flights/flight_results_screen.dart';
import '../../features/flights/flight_checkout_screen.dart';
import '../../models/flight_result_models.dart';
import '../../features/flights/widgets/checkout/payment_webview_screen.dart';
import '../../features/home/widgets/static_page.dart';
import '../../shared/widgets/main_layout.dart';

class AppRouter {
  static final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

  static Page<dynamic> _logoTransition(BuildContext context, GoRouterState state, Widget child) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 1000),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        double logoOpacity = 0.0;
        if (animation.value < 0.4) {
          logoOpacity = (animation.value / 0.4).clamp(0.0, 1.0);
        } else if (animation.value < 0.8) {
          logoOpacity = (1.0 - (animation.value - 0.4) / 0.4).clamp(0.0, 1.0);
        }
        double pageOpacity = 0.0;
        if (animation.value > 0.7) {
          pageOpacity = ((animation.value - 0.7) / 0.3).clamp(0.0, 1.0);
        }
        return Stack(
          children: [
            Container(color: Colors.white),
            Opacity(opacity: pageOpacity, child: child),
            if (logoOpacity > 0)
              Center(child: Opacity(opacity: logoOpacity, child: Image.asset('assets/images/logo-blue.png', width: 200))),
          ],
        );
      },
    );
  }

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: <RouteBase>[
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainLayout(child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => _logoTransition(context, state, const HomeScreen()),
          ),
          GoRoute(
            path: '/login',
            pageBuilder: (context, state) => _logoTransition(context, state, const LoginScreen()),
          ),
          GoRoute(
            path: '/register',
            pageBuilder: (context, state) => _logoTransition(context, state, const RegisterScreen()),
          ),
          GoRoute(
            path: '/otp',
            pageBuilder: (context, state) {
              final email = state.extra as String;
              return _logoTransition(context, state, OtpScreen(email: email));
            },
          ),
          GoRoute(
            path: '/forgot-password',
            pageBuilder: (context, state) => _logoTransition(context, state, const ForgotPasswordScreen()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => _logoTransition(context, state, const ProfileScreen()),
          ),
          GoRoute(
            path: '/flight-results',
            pageBuilder: (context, state) => _logoTransition(context, state, const FlightResultsScreen()),
          ),
          GoRoute(
            path: '/flight-checkout',
            pageBuilder: (context, state) {
              final itinerary = state.extra as AirItinerary?;
              return _logoTransition(context, state, FlightCheckoutScreen(itinerary: itinerary));
            },
          ),
          // Static Pages
          GoRoute(
            path: '/about',
            pageBuilder: (context, state) => _logoTransition(context, state, const StaticPage(titleKey: 'footer.aboutUs', slug: 'about-us')),
          ),
          GoRoute(
            path: '/contact',
            pageBuilder: (context, state) => _logoTransition(context, state, const StaticPage(titleKey: 'footer.contactUs', slug: 'contact')),
          ),
          GoRoute(
            path: '/privacy',
            pageBuilder: (context, state) => _logoTransition(context, state, const StaticPage(titleKey: 'footer.privacyPolicy', slug: 'privacy-policy')),
          ),
          GoRoute(
            path: '/terms',
            pageBuilder: (context, state) => _logoTransition(context, state, const StaticPage(titleKey: 'footer.terms', slug: 'terms')),
          ),
        ],
      ),
      GoRoute(
        path: '/payment-webview',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final url = state.uri.queryParameters['url'] ?? '';
          return PaymentWebViewScreen(url: url);
        },
      ),
    ],
  );
}

