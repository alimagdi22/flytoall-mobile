import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/flight_checkout_state_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../models/flight_result_models.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/services/global_state_service.dart';

class BrandedFaresSelection extends StatelessWidget {
  const BrandedFaresSelection({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<FlightCheckoutStateService, FlightSearchResponse?>(
      selector: (_, state) => state.brandedFares,
      builder: (context, response, _) {
        final brands = response?.brands ?? [];
        final premiumBrand = brands.length > 1 ? brands[1] : null;

        // If there's no branded fares AND it's just the basic one, we might still want to show it
        // to confirm the user's selection, or we can hide it if there's truly only one option.
        // However, the user specifically mentioned it's not rendered when it fails.
        // So we should show it.
        
        final state = context.read<FlightCheckoutStateService>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                tr('checkout.chooseFareType'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            _FareTypeCard(
              title: tr('checkout.brandedFares.economy'),
              brand: null,
              price:
                  state
                      .selectedFlight
                      ?.airItineraryDTO
                      ?.itinTotalFare
                      .amount ??
                  0,
              currencyCode: state.selectedFlight?.airItineraryDTO?.itinTotalFare.currencyCode,
              isSelected: state.selectedBrand == null,
              onSelect: () => state.selectBrand(null),
              features: [
                tr('checkout.basicFare'),
                tr('checkout.standardBaggage'),
              ],
            ),
            if (premiumBrand != null) ...[
              const SizedBox(height: 12),
              _FareTypeCard(
                title: tr('checkout.brandedFares.economyFlexible'),
                brand: premiumBrand,
                price: premiumBrand.itinTotalFare.amount,
                currencyCode: premiumBrand.itinTotalFare.currencyCode,
                isSelected:
                    state.selectedBrand?.brandId == premiumBrand.brandId,
                onSelect: () => state.selectBrand(premiumBrand),
                features: [
                  tr('flight-result.refundable'),
                  tr('checkout.extraBaggage'),
                ],
                isPremium: true,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _FareTypeCard extends StatelessWidget {
  final String title;
  final Brand? brand;
  final num price;
  final String? currencyCode;
  final bool isSelected;
  final VoidCallback onSelect;
  final List<String> features;
  final bool isPremium;

  const _FareTypeCard({
    required this.title,
    required this.brand,
    required this.price,
    this.currencyCode,
    required this.isSelected,
    required this.onSelect,
    required this.features,
    this.isPremium = false,
  });

  @override
  Widget build(BuildContext context) {
    final globalState = Provider.of<GlobalStateService>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onSelect,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.blueOne.withValues(alpha: 0.05)
              : (isDark ? const Color(0xFF1E2D45) : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.blueOne : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: isSelected ? AppTheme.blueOne : Colors.grey,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isSelected ? AppTheme.blueOne : (isDark ? Colors.white : Colors.black87),
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              globalState.formatPrice(price.toDouble(), currencyCode: currencyCode),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            ...features.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check,
                      size: 14,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        f,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
