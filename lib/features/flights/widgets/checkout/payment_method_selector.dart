import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/services/flight_checkout_state_service.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/services/global_state_service.dart';
import '../../../../core/utils/responsive_utils.dart';

class PaymentMethodSelector extends StatelessWidget {
  const PaymentMethodSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FlightCheckoutStateService>();
    final globalState = context.watch<GlobalStateService>();
    final gateways = state.paymentGateways;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (gateways.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppTheme.blueOne,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                tr('checkout.loadingPaymentMethods'),
                style: TextStyle(
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 16),
          child: Text(
            tr('checkout.selectPaymentMethod'),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: gateways.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final gateway = gateways[index];
            final isSelected = state.selectedGateway?.gatewayType == gateway.gatewayType;

            return InkWell(
              onTap: () => state.selectGateway(gateway),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                child: Row(
                  children: [
                    // Radio indicator
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? AppTheme.blueOne : Colors.transparent,
                        border: Border.all(
                          color: isSelected ? AppTheme.blueOne : Colors.grey.shade400,
                          width: 2,
                        ),
                      ),
                      child: isSelected
                          ? const Center(
                              child: Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 13,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 14),

                    // Logo
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: _buildIcon(gateway.cardImg),
                    ),
                    const SizedBox(width: 12),

                    // Name
                    Expanded(
                      child: Text(
                        gateway.gatewayType,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),

                    // Fee badge if any
                    if (gateway.amount > 0)
                      Text(
                        '+ ${globalState.formatPrice(gateway.amount.toDouble(), currencyCode: gateway.currency)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildIcon(String path) {
    if (path.isEmpty) {
      return const Icon(Icons.payment, size: 22, color: Colors.grey);
    }
    
    // Check if it's a URL or a local asset path
    if (path.startsWith('http')) {
      return Image.network(
        path,
        width: 32,
        height: 32,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.payment, size: 22, color: Colors.grey),
      );
    }

    if (path.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        path,
        width: 32,
        height: 32,
        fit: BoxFit.contain,
        placeholderBuilder: (context) => const Icon(Icons.payment, size: 22, color: Colors.grey),
      );
    } else {
      return Image.asset(
        path,
        width: 32,
        height: 32,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.payment, size: 22, color: Colors.grey),
      );
    }
  }
}
