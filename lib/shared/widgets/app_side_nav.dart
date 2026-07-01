import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/global_state_service.dart';
import '../../core/services/auth_state_service.dart';

class AppSideNav extends StatelessWidget {
  const AppSideNav({super.key});

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.85,
      backgroundColor: colorScheme.surface,
      child: Consumer2<GlobalStateService, AuthStateService>(
        builder: (context, globalState, authState, _) {
          return SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 12.0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('header.menu'),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: Icon(
                            Icons.search,
                            color: colorScheme.onSurface,
                            size: 20,
                          ),
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    children: [
                      // Profile Section
                      _buildProfileCard(context, authState),
                      const SizedBox(height: 20),

                      // Theme Switcher Section
                      _buildSectionHeader(context, tr('sideNav.settings')),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            _buildThemeOption(
                              context,
                              globalState,
                              mode: ThemeMode.light,
                              icon: Icons.light_mode_outlined,
                              label: 'Light Mode',
                            ),
                            const Divider(height: 8),
                            _buildThemeOption(
                              context,
                              globalState,
                              mode: ThemeMode.dark,
                              icon: Icons.dark_mode_outlined,
                              label: 'Dark Mode',
                            ),
                            const Divider(height: 8),
                            _buildThemeOption(
                              context,
                              globalState,
                              mode: ThemeMode.system,
                              icon: Icons.settings_brightness_outlined,
                              label: 'System Default',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Language & Currency Quick Selectors
                      Row(
                        children: [
                          Expanded(
                            child: _buildPreferenceTile(
                              context,
                              icon: Icons.language,
                              title: tr('header.language'),
                              value: globalState.currentLanguage == 'en'
                                  ? 'English'
                                  : 'العربية',
                              onTap: () =>
                                  _showLanguageDialog(context, globalState),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildPreferenceTile(
                              context,
                              icon: Icons.monetization_on,
                              title: tr('header.currency'),
                              value:
                                  globalState.currentCurrency?.currencyCode ??
                                  '',
                              onTap: () =>
                                  _showCurrencyDialog(context, globalState),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Shortcuts Grid
                      _buildSectionHeader(context, tr('sideNav.menu')),
                      const SizedBox(height: 12),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 2.2,
                        children: [
                          _buildShortcutItem(
                            context,
                            tr('header.home'),
                            Icons.home,
                            Colors.blue,
                            '/',
                          ),
                          _buildShortcutItem(
                            context,
                            tr('header.aboutUs'),
                            Icons.info,
                            Colors.orange,
                            '/about',
                          ),
                          _buildShortcutItem(
                            context,
                            tr('header.contactUs'),
                            Icons.contact_support,
                            Colors.green,
                            '/contact',
                          ),
                          _buildShortcutItem(
                            context,
                            tr('footer.privacyPolicy'),
                            Icons.privacy_tip,
                            Colors.purple,
                            '/privacy',
                          ),
                          _buildShortcutItem(
                            context,
                            tr('footer.terms'),
                            Icons.description,
                            Colors.red,
                            '/terms',
                          ),
                          _buildShortcutItem(
                            context,
                            tr('footer.helpCenter'),
                            Icons.help,
                            Colors.teal,
                            '/contact',
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Help & Support
                      _buildExpansionTile(
                        context,
                        icon: Icons.help_outline,
                        title: tr('footer.helpCenter'),
                        children: [
                          _buildContactItem(
                            context: context,
                            icon: Icons.email_outlined,
                            label: tr('footer.email'),
                            value: 'reservations@Maalem-Tours.com',
                            onTap: () => _launchURL(
                              'mailto:reservations@Maalem-Tours.com',
                            ),
                          ),
                          _buildContactItem(
                            context: context,
                            icon: Icons.phone_outlined,
                            label: '+20 121 111 0310',
                            value: '( Support )',
                            onTap: () => _launchURL('tel:+201211110310'),
                          ),
                        ],
                      ),

                      // Settings & Privacy (Extra options)
                      _buildExpansionTile(
                        context,
                        icon: Icons.settings_outlined,
                        title: tr('header.menu'), // Changed to "Menu/Settings"
                        children: [
                          ListTile(
                            leading: Icon(
                              Icons.security,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            title: Text(tr('user.profile.changePassword')),
                            onTap: () => context.push('/profile'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Log Out
                      if (authState.isLoggedIn)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.errorContainer,
                            foregroundColor: colorScheme.onErrorContainer,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () => authState.logout(),
                          child: Text(
                            tr('user.sideNav.signOut'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),

                      const SizedBox(height: 40),

                      Center(
                        child: Text(
                          '${tr('footer.rights')} © 2026 flytoall',
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context,
    GlobalStateService globalState, {
    required ThemeMode mode,
    required IconData icon,
    required String label,
  }) {
    final isSelected = globalState.themeMode == mode;
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => globalState.updateThemeMode(mode),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? colorScheme.primary : colorScheme.onSurface,
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, size: 16, color: colorScheme.primary),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, AuthStateService authState) {
    String initials = 'G';
    String name = 'Guest';
    String subtitle = 'Sign in to your account';

    if (authState.isLoggedIn && authState.user != null) {
      final user = authState.user!;
      initials = user.firstName.isNotEmpty
          ? user.firstName[0].toUpperCase()
          : 'U';
      name = '${user.firstName} ${user.lastName}';
      subtitle = 'See your profile';
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: colorScheme.primary,
            child: Text(
              initials,
              style: TextStyle(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: colorScheme.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.arrow_drop_down_circle,
              color: colorScheme.onSurfaceVariant,
              size: 20,
            ),
            onPressed: () {
              if (authState.isLoggedIn) {
                context.push('/profile');
              } else {
                context.push('/login');
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPreferenceTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final colorScheme = Theme.of(context).colorScheme;
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
      ),
    );
  }

  Widget _buildShortcutItem(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    String path,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () {
        Navigator.pop(context);
        context.go(path);
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.05)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
                color: colorScheme.onSurface,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpansionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.05)),
      ),
      child: ExpansionTile(
        leading: Icon(icon, color: colorScheme.onSurfaceVariant),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: colorScheme.onSurface,
          ),
        ),
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        children: children,
      ),
    );
  }

  Widget _buildContactItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: Icon(icon, color: AppTheme.orangeOne, size: 20),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13,
          color: colorScheme.onSurface,
        ),
      ),
      subtitle: Text(
        value,
        style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant),
      ),
      onTap: onTap,
    );
  }

  void _showLanguageDialog(
    BuildContext context,
    GlobalStateService globalState,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('header.selectLanguage')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDialogItem(context, globalState, 'en', 'English', '🇺🇸'),
            _buildDialogItem(context, globalState, 'ar', 'العربية', '🇦🇪'),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogItem(
    BuildContext context,
    GlobalStateService globalState,
    String code,
    String label,
    String flag,
  ) {
    final isSelected = globalState.currentLanguage == code;
    return ListTile(
      leading: Text(flag, style: const TextStyle(fontSize: 24)),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check, color: Colors.green)
          : null,
      onTap: () async {
        Navigator.pop(context);
        Navigator.pop(context);
        await context.setLocale(Locale(code));
        await globalState.updateLanguage(code);
      },
    );
  }

  void _showCurrencyDialog(
    BuildContext context,
    GlobalStateService globalState,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('header.selectCurrency')),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: globalState.availableCurrencies.length,
            itemBuilder: (context, index) {
              final c = globalState.availableCurrencies[index];
              final isSelected =
                  globalState.currentCurrency?.currencyCode == c.currencyCode;
              return ListTile(
                leading: c.imageUrl.isNotEmpty
                    ? Image.network(
                        c.imageUrl,
                        width: 32,
                        height: 20,
                        errorBuilder: (_, _, _) => const Icon(Icons.money),
                      )
                    : const Icon(Icons.money),
                title: Text(
                  c.currencyCode,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                trailing: isSelected
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                  globalState.setCurrency(c);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
