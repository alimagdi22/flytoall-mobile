import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/flight_checkout_state_service.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/services/global_state_service.dart';
import 'package:go_router/go_router.dart';
import '../../../../models/flight_result_models.dart';

class FareBreakdownSummary extends StatelessWidget {
  const FareBreakdownSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<FlightCheckoutStateService, (SelectedFlightResponse?, Brand?, MergedGate?, num, bool, bool, int, AirItinerary?)>(
      selector: (_, s) => (
        s.selectedFlight,
        s.selectedBrand,
        s.selectedGateway,
        s.totalAmount,
        s.isLoading,
        s.saveBookingLoader,
        s.currentStep,
        s.checkoutItinerary,
      ),
      builder: (context, data, _) {
        final selectedBrand = data.$2;
        final selectedGateway = data.$3;
        final total = data.$4;
        final isLoading = data.$5;
        final saveBookingLoader = data.$6;
        final currentStep = data.$7;
        final checkoutItin = data.$8;

        final globalState = context.watch<GlobalStateService>();

        if (checkoutItin == null) return const SizedBox.shrink();

        final basePrice = checkoutItin.itinTotalFare.amount;
        final brandedDiff = selectedBrand != null
            ? (selectedBrand.itinTotalFare.amount - basePrice)
            : 0;
        final gatewayCharge = selectedGateway?.amount ?? 0;

        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Color(0xFF3D5A80),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Row(
                  label: tr('checkout.baseFare'),
                  value: globalState.formatPrice(
                    basePrice.toDouble(),
                    currencyCode:
                        checkoutItin.itinTotalFare.currencyCode,
                  ),
                  isDark: isDark,
                ),
                if (brandedDiff != 0)
                  _Row(
                    label: tr('checkout.premiumUpgrade'),
                    value: globalState.formatPrice(
                      brandedDiff.toDouble(),
                      currencyCode: selectedBrand?.itinTotalFare.currencyCode,
                    ),
                    isDark: isDark,
                  ),
                if (gatewayCharge != 0)
                  _Row(
                    label: tr('checkout.paymentCharge'),
                    value: globalState.formatPrice(
                      gatewayCharge.toDouble(),
                      currencyCode: selectedGateway?.currency,
                    ),
                    isDark: isDark,
                  ),
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tr('checkout.totalAmount'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        letterSpacing: 0.2,
                      ),
                    ),
                    Text(
                      globalState.formatPrice(
                        total.toDouble(),
                        currencyCode:
                            checkoutItin.itinTotalFare.currencyCode,
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: (isLoading || saveBookingLoader)
                      ? null
                      : () => _handleAction(context, context.read<FlightCheckoutStateService>()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.blueOne,
                    disabledBackgroundColor: Colors.white.withValues(alpha: 0.5),
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    elevation: 0,
                  ),
                  child: (isLoading || saveBookingLoader)
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppTheme.blueOne,
                          ),
                        )
                      : Text(
                          currentStep == 0
                              ? tr('checkout.continueToDetails')
                              : tr('checkout.confirmPay'),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: AppTheme.blueOne,
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleAction(
    BuildContext context,
    FlightCheckoutStateService state,
  ) async {
    if (state.currentStep == 0) {
      if (state.validateStepOne()) {
        state.setStep(1);
        await state.fetchGateways();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('checkout.enterValidContact'))),
        );
      }
    } else {
      final depDate = state.selectedFlight?.searchCriteria.flights.first.departingOnDate ?? '';
      if (state.validateStepTwo(depDate)) {
        final result = await state.processBooking();
        
        if (!context.mounted) return;
        if (result == null) return;

        if (result['status'] == 'Redirect') {
          final url = result['url'];
          if (url != null) {
            _showPaymentWebView(context, url);
          }
        }
      } else {
        // Find first invalid passenger and scroll to it
        final departureDate = DateTime.tryParse(depDate) ?? DateTime.now();
        for (var p in state.passengers) {
          if (!p.validate(departureDate)) {
             final context = p.formKey.currentContext;
             if (context != null) {
               Scrollable.ensureVisible(context, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
             }
             break;
          }
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('checkout.completeTravelerDetails'))),
        );
      }
    }
  }

  void _showPaymentWebView(BuildContext context, String url) {
    context.push('/payment-webview?url=${Uri.encodeComponent(url)}');
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _Row({required this.label, required this.value, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFB0C4DE),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
