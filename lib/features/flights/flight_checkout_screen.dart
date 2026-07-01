import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/flight_checkout_state_service.dart';
import '../../core/theme/app_theme.dart';
import '../../models/flight_result_models.dart';
import 'widgets/checkout/flight_summary_card.dart';
import 'widgets/checkout/branded_fares_selection.dart';
import 'widgets/checkout/passenger_form.dart';
import 'widgets/checkout/payment_method_selector.dart';
import 'widgets/checkout/fare_breakdown_summary.dart';
import 'widgets/checkout/checkout_skeleton_loader.dart';
import '../../core/utils/responsive_utils.dart';
import 'package:easy_localization/easy_localization.dart';

class FlightCheckoutScreen extends StatefulWidget {
  final AirItinerary? itinerary;

  const FlightCheckoutScreen({super.key, this.itinerary});

  @override
  State<FlightCheckoutScreen> createState() => _FlightCheckoutScreenState();
}

class _FlightCheckoutScreenState extends State<FlightCheckoutScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.itinerary != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<FlightCheckoutStateService>().initCheckout(
          widget.itinerary!,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);
    final theme = Theme.of(context);

    return Consumer<FlightCheckoutStateService>(
      builder: (context, state, child) {
        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            title: Text(
              state.currentStep == 0
                  ? tr('checkout.step1')
                  : tr('checkout.step2'),
              style: TextStyle(fontSize: 18.sp),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                if (state.currentStep > 0) {
                  state.setStep(0);
                } else {
                  context.pop();
                }
              },
            ),
          ),
          body: Stack(
            children: [
              widget.itinerary == null
                  ? Center(child: Text(tr('checkout.noFlightSelected')))
                  : _buildBody(state),
              if (state.payLaterLoader || state.payLaterSuccess != null)
                _buildPayLaterOverlay(context, state),
            ],
          ),
          bottomNavigationBar: widget.itinerary != null && !state.isLoading
              ? const FareBreakdownSummary()
              : null,
        );
      },
    );
  }

  Widget _buildPayLaterOverlay(
    BuildContext context,
    FlightCheckoutStateService state,
  ) {
    final isSuccess = state.payLaterSuccess == true;
    final isError = state.payLaterSuccess == false;
    final isLoading = state.payLaterLoader;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      color: Colors.black.withValues(alpha: 0.5),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colorScheme.onSurface.withValues(alpha: 0.1),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoading) ...[
                const CircularProgressIndicator(color: AppTheme.blueOne),
                const SizedBox(height: 24),
                Text(
                  tr('checkout.processing'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20.sp,
                  ),
                ),
                const SizedBox(height: 8),
                Text(tr('checkout.pleaseWait'), textAlign: TextAlign.center),
              ] else if (isSuccess) ...[
                const Icon(Icons.check_circle, color: Colors.green, size: 64),
                const SizedBox(height: 16),
                Text(
                  tr('checkout.success'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20.sp,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tr('checkout.bookingCreated'),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Text(
                  tr('checkout.contactUsAt'),
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                const Text(
                  '+20 121 111 0310',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Text(
                  'reservations@Maalem-Tours.com',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      state.closePayLaterPopup(true);
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(tr('checkout.done')),
                  ),
                ),
              ] else if (isError) ...[
                const Icon(Icons.error, color: Colors.red, size: 64),
                const SizedBox(height: 16),
                Text(
                  tr('checkout.failed'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20.sp,
                  ),
                ),
                const SizedBox(height: 8),
                Text(tr('checkout.bookingError'), textAlign: TextAlign.center),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => state.closePayLaterPopup(false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(tr('searchBox.close')),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(FlightCheckoutStateService state) {
    if (state.isLoading && state.selectedFlight == null) {
      return const CheckoutSkeletonLoader();
    }

    if (state.errorMessage != null && state.selectedFlight == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                tr('flight-result.apiErrorSub'),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => state.fetchCheckoutData(widget.itinerary!),
                child: Text(tr('checkout.retry')),
              ),
            ],
          ),
        ),
      );
    }

    debugPrint(
      '🛠️ Checkout Body Build: Step: ${state.currentStep}, BrandedFares: ${state.brandedFares != null}',
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stepper Indicator
          _buildStepper(state.currentStep),
          const SizedBox(height: 16),

          if (state.currentStep == 0) ...[
            FlightSummaryCard(itinerary: widget.itinerary!),
            const SizedBox(height: 16),
            _buildContactSection(state),
            const SizedBox(height: 16),
            BrandedFaresSelection(),
          ] else ...[
            _buildPassengersSection(state),
            const SizedBox(height: 16),
            const PaymentMethodSelector(),
          ],
          const SizedBox(height: 100), // Space for bottom summary
        ],
      ),
    );
  }

  Widget _buildStepper(int step) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.shade100,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StepIndicator(
              number: 1,
              label: tr('checkout.flight'),
              isActive: step >= 0,
              isCompleted: step > 0,
            ),
          ),
          Container(
            width: 48,
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: step >= 1
                    ? [activeColor, activeColor]
                    : [
                        activeColor.withValues(alpha: 0.3),
                        isDark ? Colors.white12 : Colors.grey.shade200,
                      ],
              ),
            ),
          ),
          Expanded(
            child: _StepIndicator(
              number: 2,
              label: tr('checkout.travelers'),
              isActive: step >= 1,
              isCompleted: step > 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection(FlightCheckoutStateService state) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.shade200,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Icon(Icons.contact_mail_outlined, color: activeColor, size: 22),
                const SizedBox(width: 8),
                Text(
                  tr('checkout.contactInformation'),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16.sp,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: state.emailController,
              decoration: InputDecoration(
                labelText: tr('checkout.emailAddress'),
                prefixIcon: const Icon(Icons.email_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: isDark ? Colors.white10 : Colors.grey.shade300,
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: activeColor, width: 2),
                ),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => _showCountryPicker(context, state),
                  child: Container(
                    width: 100.w,
                    height: 56,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF0F172A)
                          : Colors.grey.shade50,
                      border: Border.all(
                        color: isDark ? Colors.white10 : Colors.grey.shade300,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          state.selectedContactCountryCode != null
                              ? '+${state.selectedContactCountryCode}'
                              : tr('checkout.code'),
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        Icon(
                          Icons.arrow_drop_down,
                          color: isDark ? Colors.white60 : Colors.grey.shade600,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: state.phoneController,
                    decoration: InputDecoration(
                      labelText: tr('checkout.phoneNumber'),
                      prefixIcon: const Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: isDark ? Colors.white10 : Colors.grey.shade300,
                          width: 1.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: activeColor, width: 2),
                      ),
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCountryPicker(
    BuildContext context,
    FlightCheckoutStateService state,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return _CountrySearchModal(
          countries: state.countries,
          onSelect: (country) {
            state.setContactCountry(country);
            Navigator.pop(context);
          },
        );
      },
    );
  }

  Widget _buildPassengersSection(FlightCheckoutStateService state) {
    final depDate =
        state.selectedFlight?.searchCriteria.flights.first.departingOnDate ??
        '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            tr('checkout.travelerDetails'),
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
          ),
        ),
        ...state.passengers.asMap().entries.map((entry) {
          return PassengerForm(
            data: entry.value,
            index: entry.key,
            departureDate: DateTime.tryParse(depDate) ?? DateTime.now(),
          );
        }),
      ],
    );
  }
}

class _CountrySearchModal extends StatefulWidget {
  final List<Country> countries;
  final Function(Country) onSelect;

  const _CountrySearchModal({required this.countries, required this.onSelect});

  @override
  State<_CountrySearchModal> createState() => _CountrySearchModalState();
}

class _CountrySearchModalState extends State<_CountrySearchModal> {
  late List<Country> _filteredCountries;

  @override
  void initState() {
    super.initState();
    _filteredCountries = widget.countries;
  }

  void _filterCountries(String query) {
    setState(() {
      _filteredCountries = widget.countries
          .where(
            (c) =>
                c.countryName.toLowerCase().contains(query.toLowerCase()) ||
                (c.phoneCode?.toString().contains(query) ?? false),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.9,
      minChildSize: 0.5,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.onSurface.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextFormField(
                autofocus: true,
                decoration: InputDecoration(
                  hintText: tr('searchBox.placeholder'),
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                onChanged: _filterCountries,
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: _filteredCountries.length,
                itemBuilder: (context, index) {
                  final country = _filteredCountries[index];
                  return ListTile(
                    title: Text(country.countryName),
                    trailing: Text('+${country.phoneCode ?? ""}'),
                    onTap: () => widget.onSelect(country),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int number;
  final String label;
  final bool isActive;
  final bool isCompleted;

  const _StepIndicator({
    required this.number,
    required this.label,
    required this.isActive,
    this.isCompleted = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isCompleted
                ? activeColor
                : (isActive
                      ? activeColor.withValues(alpha: 0.15)
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.grey.shade100)),
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive
                  ? activeColor
                  : (isDark ? Colors.white12 : Colors.grey.shade300),
              width: isActive ? 2 : 1,
            ),
            boxShadow: isActive && !isCompleted
                ? [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.3),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check, color: Colors.white, size: 16)
                : Text(
                    number.toString(),
                    style: TextStyle(
                      color: isActive ? activeColor : Colors.grey,
                      fontWeight: FontWeight.w800,
                      fontSize: 14.sp,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            color: isActive
                ? (isDark ? Colors.white : AppTheme.blueOne)
                : Colors.grey,
            fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
