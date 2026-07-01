import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/auth_state_service.dart';
import 'app_side_nav.dart';
import '../../core/utils/responsive_utils.dart';

class MainLayout extends StatefulWidget {
  final Widget child;
  const MainLayout({super.key, required this.child});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location == '/') return 0;
    if (location == '/about') return 1;
    if (location == '/contact') return 2;
    if (location == '/profile' || location == '/login') return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/about');
        break;
      case 2:
        context.go('/contact');
        break;
      case 3:
        final authState = Provider.of<AuthStateService>(context, listen: false);
        if (authState.isLoggedIn) {
          context.go('/profile');
        } else {
          context.push('/login');
        }
        break;
      case 4:
        _scaffoldKey.currentState?.openEndDrawer();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);
    final selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      key: _scaffoldKey,
      body: widget.child,
      endDrawer: const AppSideNav(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: (index) => _onItemTapped(index, context),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Theme.of(context).cardColor,
          selectedItemColor: AppTheme.blueOne,
          unselectedItemColor: Theme.of(context).colorScheme.onSurfaceVariant,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          items: [
            BottomNavigationBarItem(
              icon: Icon(selectedIndex == 0 ? Icons.home : Icons.home_outlined),
              label: tr('header.home'),
            ),
            BottomNavigationBarItem(
              icon: Icon(selectedIndex == 1 ? Icons.info : Icons.info_outline),
              label: tr('header.aboutUs'),
            ),
            BottomNavigationBarItem(
              icon: Icon(
                selectedIndex == 2
                    ? Icons.contact_support
                    : Icons.contact_support_outlined,
              ),
              label: tr('header.contactUs'),
            ),
            BottomNavigationBarItem(
              icon: Icon(
                selectedIndex == 3 ? Icons.person : Icons.person_outline,
              ),
              label: tr(
                'header.user-management',
              ), // I'll add this key if missing
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.menu),
              label: tr('header.menu'), // Using "More" or "Menu"
            ),
          ],
        ),
      ),
    );
  }
}
