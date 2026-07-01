import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/services/global_state_service.dart';

class GlobalHeaderActions extends StatelessWidget {
  const GlobalHeaderActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GlobalStateService>(
      builder: (context, globalState, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Currency Selector
            _HeaderIconButton(
              icon: Icons.monetization_on_outlined,
              label: globalState.currentCurrency?.currencyCode ?? '',
              onPressed: () => _showCurrencyBottomSheet(context, globalState),
            ),
            const SizedBox(width: 8),
            // Language Selector
            _HeaderIconButton(
              icon: Icons.language_outlined,
              label: globalState.currentLanguage.toUpperCase(),
              onPressed: () => _showLanguageBottomSheet(context, globalState),
            ),
          ],
        );
      },
    );
  }

  void _showLanguageBottomSheet(
    BuildContext context,
    GlobalStateService globalState,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        return Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                tr('header.selectLanguage'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildLanguageItem(context, globalState, 'en', 'English', '🇺🇸'),
              _buildLanguageItem(context, globalState, 'ar', 'العربية', '🇦🇪'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageItem(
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
        await context.setLocale(Locale(code));
        await globalState.updateLanguage(code);
      },
    );
  }

  void _showCurrencyBottomSheet(
    BuildContext context,
    GlobalStateService globalState,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        return DraggableScrollableSheet(
          initialChildSize: 0.5,
          maxChildSize: 0.9,
          minChildSize: 0.3,
          expand: false,
          builder: (context, scrollController) => Container(
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  tr('header.selectCurrency'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: globalState.availableCurrencies.length,
                    itemBuilder: (context, index) {
                      final c = globalState.availableCurrencies[index];
                      final isSelected =
                          globalState.currentCurrency?.currencyCode ==
                          c.currencyCode;
                      return ListTile(
                        leading: c.imageUrl.isNotEmpty
                            ? Image.network(
                                c.imageUrl,
                                width: 32,
                                height: 20,
                                errorBuilder: (_, _, _) =>
                                    const Icon(Icons.money),
                              )
                            : const Icon(Icons.money),
                        title: Text(
                          c.currencyCode,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(c.currencyName),
                        trailing: isSelected
                            ? const Icon(Icons.check, color: Colors.green)
                            : null,
                        onTap: () {
                          Navigator.pop(context);
                          globalState.setCurrency(c);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _HeaderIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
