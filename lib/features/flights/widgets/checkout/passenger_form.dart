import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/flight_checkout_state_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive_utils.dart';
import 'package:easy_localization/easy_localization.dart';

class PassengerForm extends StatefulWidget {
  final PassengerFormData data;
  final int index;
  final DateTime departureDate;

  const PassengerForm({
    super.key,
    required this.data,
    required this.index,
    required this.departureDate,
  });

  @override
  State<PassengerForm> createState() => _PassengerFormState();
}

class _PassengerFormState extends State<PassengerForm> {
  InputDecoration _buildInputDecoration(String label, IconData icon) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;

    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20, color: isDark ? Colors.white60 : Colors.grey.shade600),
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
        borderSide: BorderSide(
          color: activeColor,
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.5,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 2,
        ),
      ),
      filled: true,
      fillColor: isDark ? const Color(0xFF0F172A) : Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    String typeLabel = '';
    switch (widget.data.type) {
      case 'ADT':
        typeLabel = tr('searchBox.adult');
        break;
      case 'CNN':
        typeLabel = tr('searchBox.child');
        break;
      case 'INF':
        typeLabel = tr('searchBox.infant');
        break;
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;
    final hasError = widget.data.showErrors && !widget.data.validate(widget.departureDate);

    return Container(
      key: widget.data.formKey,
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: hasError
              ? colorScheme.error
              : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200),
          width: hasError ? 2 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: hasError
                ? colorScheme.error.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            autovalidateMode: widget.data.showErrors 
                ? AutovalidateMode.onUserInteraction 
                : AutovalidateMode.disabled,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: activeColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.data.type == 'ADT'
                                ? Icons.person
                                : (widget.data.type == 'CNN' ? Icons.child_care : Icons.baby_changing_station),
                            color: activeColor,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$typeLabel ${widget.index + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 14.sp,
                              color: activeColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: DropdownButtonFormField<String>(
                        initialValue: widget.data.title,
                        decoration: _buildInputDecoration(tr('checkout.title'), Icons.title),
                        items: ['Mr', 'Mrs', 'Ms', 'Miss']
                            .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                            .toList(),
                        onChanged: (val) {
                          setState(() {
                            widget.data.title = val!;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: widget.data.firstName,
                        decoration: _buildInputDecoration(tr('checkout.firstName'), Icons.person_outline),
                        validator: (val) => (val == null || val.trim().length < 2)
                            ? tr('checkout.required')
                            : null,
                        onChanged: (val) {
                          if (widget.data.showErrors) setState(() {});
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: widget.data.lastName,
                  decoration: _buildInputDecoration(tr('checkout.lastName'), Icons.person_outline),
                  validator: (val) => (val == null || val.trim().length < 2)
                      ? tr('checkout.required')
                      : null,
                  onChanged: (val) {
                    if (widget.data.showErrors) setState(() {});
                  },
                ),
                const SizedBox(height: 12),
                _buildDatePicker(
                  label: tr('checkout.dob'),
                  value: widget.data.dob,
                  onTap: () => _selectDate(context),
                  error: widget.data.showErrors && widget.data.dob == null,
                  icon: Icons.cake_outlined,
                ),
                const SizedBox(height: 12),
                Consumer<FlightCheckoutStateService>(
                  builder: (context, state, _) {
                    return DropdownButtonFormField<String>(
                      initialValue: widget.data.nationality,
                      decoration: _buildInputDecoration(tr('checkout.nationality'), Icons.flag_outlined),
                      items: state.countries
                          .map((c) => DropdownMenuItem(
                                value: c.pseudoCountryCode,
                                child: Text(c.countryName),
                              ))
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          widget.data.nationality = val;
                        });
                      },
                      validator: (val) => (val == null || val.isEmpty)
                          ? tr('checkout.required')
                          : null,
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: widget.data.passportNumber,
                  decoration: _buildInputDecoration(tr('checkout.passportNumber'), Icons.card_membership_outlined),
                  onChanged: (val) {
                    widget.data.passportNumber = val;
                    if (widget.data.showErrors) setState(() {});
                  },
                  validator: (val) => (val == null || val.isEmpty)
                      ? tr('checkout.required')
                      : null,
                ),
                const SizedBox(height: 12),
                _buildDatePicker(
                  label: tr('checkout.passportExpiry'),
                  value: widget.data.passportExpiry,
                  onTap: () => _selectPassportExpiry(context),
                  error: widget.data.showErrors && widget.data.passportExpiry == null,
                  icon: Icons.date_range_outlined,
                ),
                const SizedBox(height: 12),
                Consumer<FlightCheckoutStateService>(
                  builder: (context, state, _) {
                    return DropdownButtonFormField<String>(
                      initialValue: widget.data.issuedCountry,
                      decoration: _buildInputDecoration(tr('checkout.issuedCountry'), Icons.public_outlined),
                      items: state.countries
                          .map((c) => DropdownMenuItem(
                                value: c.pseudoCountryCode,
                                child: Text(c.countryName),
                              ))
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          widget.data.issuedCountry = val;
                        });
                      },
                      validator: (val) => (val == null || val.isEmpty)
                          ? tr('checkout.required')
                          : null,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
    required bool error,
    required IconData icon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      child: IgnorePointer(
        child: TextFormField(
          decoration: _buildInputDecoration(label, icon).copyWith(
            suffixIcon: const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
            errorText: error ? tr('checkout.required') : null,
          ),
          controller: TextEditingController(
            text: value == null
                ? ''
                : DateFormat('yyyy-MM-dd', context.locale.languageCode).format(value),
          ),
          readOnly: true,
          style: TextStyle(
            fontSize: 14.sp,
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime initialDate;
    DateTime firstDate;
    DateTime lastDate;

    final depDate = widget.departureDate;

    if (widget.data.type == 'ADT') {
      initialDate = depDate.subtract(const Duration(days: 365 * 30));
      firstDate = depDate.subtract(const Duration(days: 365 * 100));
      lastDate = depDate.subtract(const Duration(days: 365 * 12));
    } else if (widget.data.type == 'CNN') {
      initialDate = depDate.subtract(const Duration(days: 365 * 7));
      firstDate = depDate.subtract(const Duration(days: 365 * 12));
      lastDate = depDate.subtract(const Duration(days: 365 * 2));
    } else {
      initialDate = depDate.subtract(const Duration(days: 30));
      firstDate = depDate.subtract(const Duration(days: 365 * 2));
      lastDate = depDate;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate.isAfter(lastDate)
          ? lastDate
          : (initialDate.isBefore(firstDate) ? firstDate : initialDate),
      firstDate: firstDate,
      lastDate: lastDate,
      locale: context.locale,
      builder: (context, child) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: isDark ? AppTheme.orangeOne : AppTheme.blueOne,
              onPrimary: Colors.white,
              surface: isDark ? const Color(0xFF0F172A) : Colors.white,
              onSurface: isDark ? Colors.white : Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        widget.data.dob = picked;
      });
      if (widget.data.showErrors && context.mounted) {
        context.read<FlightCheckoutStateService>().refresh();
      }
    }
  }

  Future<void> _selectPassportExpiry(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 365 * 2)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
      locale: context.locale,
      builder: (context, child) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: isDark ? AppTheme.orangeOne : AppTheme.blueOne,
              onPrimary: Colors.white,
              surface: isDark ? const Color(0xFF0F172A) : Colors.white,
              onSurface: isDark ? Colors.white : Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        widget.data.passportExpiry = picked;
      });
      if (widget.data.showErrors && context.mounted) {
        context.read<FlightCheckoutStateService>().refresh();
      }
    }
  }
}
