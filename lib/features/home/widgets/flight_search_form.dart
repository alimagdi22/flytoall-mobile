import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/flight_result_state_service.dart';
import '../../../core/services/flight_search_state_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/api/flight_search_api_service.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/extensions/string_extensions.dart';
import '../../../core/constants/recommended_airports.dart';

/// The main Flight Search Form displayed on the Home screen.
/// Supports One Way, Round Trip, and Multi City modes.
class FlightSearchForm extends StatefulWidget {
  const FlightSearchForm({super.key});

  @override
  State<FlightSearchForm> createState() => _FlightSearchFormState();
}

class _FlightSearchFormState extends State<FlightSearchForm> {
  /// Opens the airport search modal for a specific segment.
  /// [isOrigin] = true means we're selecting the origin (From), false = destination (To).
  void _showAirportSearch(BuildContext context, bool isOrigin, int segmentIndex) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AirportSearchModal(isOrigin: isOrigin, segmentIndex: segmentIndex),
    );
  }

  void _showPassengerSelection(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const PassengerSelectionModal(),
    );
  }

  Future<void> _selectDate(BuildContext context, int segmentIndex, FlightSearchStateService state, {bool isReturn = false}) async {
    final initialDate = isReturn
        ? state.returnDate ?? (state.segments[0].departureDate ?? DateTime.now())
        : state.segments[segmentIndex].departureDate ?? DateTime.now();

    DateTime firstDate = DateTime.now();
    if (isReturn) {
      firstDate = state.segments[0].departureDate ?? DateTime.now();
    } else if (segmentIndex > 0 && state.segments[segmentIndex - 1].departureDate != null) {
      firstDate = state.segments[segmentIndex - 1].departureDate!;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate.isBefore(firstDate) ? firstDate : initialDate,
      firstDate: firstDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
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

    if (picked != null) {
      if (isReturn) {
        state.setReturnDate(picked);
      } else {
        state.updateSegmentDate(segmentIndex, picked);
      }
    }
  }

  String _formatDate(BuildContext context, DateTime? date) {
    if (date == null) return tr('searchBox.datePicker');
    return DateFormat('EEE, dd MMM yyyy', context.locale.languageCode).format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FlightSearchStateService>(
      builder: (context, state, child) {
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Trip Type Selector ────────────────────────────────────────
                Row(
                  children: TripType.values.map((t) {
                     final isDark = Theme.of(context).brightness == Brightness.dark;
                    final labels = {
                      TripType.oneWay: tr('searchBox.oneway'),
                      TripType.roundTrip: tr('searchBox.roundtrip'),
                      TripType.multiCity: tr('searchBox.multicity'),
                    };
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: ChoiceChip(
                          label: Text(labels[t]!, style: const TextStyle(fontSize: 11)),
                          selected: state.tripType == t,
                          onSelected: (_) => state.setTripType(t),
                          selectedColor: isDark ? AppTheme.orangeOne : AppTheme.blueOne,
                          backgroundColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
                          labelStyle: TextStyle(
                            color: state.tripType == t 
                                ? Colors.white 
                                : (isDark ? Colors.white70 : Colors.black87),
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // ── Flight Segments ───────────────────────────────────────────
                // For OneWay/RoundTrip: shows 1 segment.
                // For MultiCity: shows all segments dynamically.
                ...List.generate(state.segments.length, (i) {
                  return _buildSegmentRow(context, state, i);
                }),

                // ── Add/Remove Flight buttons (MultiCity only) ────────────────
                if (state.tripType == TripType.multiCity) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Add Flight button (max 4 legs)
                      TextButton.icon(
                        onPressed: state.segments.length < 4 ? () => state.addSegment() : null,
                        icon: const Icon(Icons.add_circle_outline, color: AppTheme.blueOne),
                        label: Text(tr('searchBox.addReturn'), style: const TextStyle(color: AppTheme.blueOne)),
                      ),
                      // Remove last flight button (min 2 legs)
                      if (state.segments.length > 2)
                        TextButton.icon(
                          onPressed: () => state.removeSegment(state.segments.length - 1),
                          icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                          label: Text(tr('searchBox.close'), style: const TextStyle(color: Colors.red)),
                        ),
                    ],
                  ),
                ],

                // ── Dates Row (OneWay / RoundTrip only) ───────────────────────
                // MultiCity dates are handled inline per segment.
                if (state.tripType != TripType.multiCity) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDateBox(
                          label: tr('searchBox.depart'),
                          value: _formatDate(context, state.segments[0].departureDate),
                          icon: Icons.flight_takeoff,
                          onTap: () => _selectDate(context, 0, state),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildDateBox(
                          label: tr('searchBox.return'),
                          value: state.tripType == TripType.oneWay
                              ? '---'
                              : _formatDate(context, state.returnDate),
                          icon: Icons.flight_land,
                          enabled: state.tripType != TripType.oneWay,
                          onTap: state.tripType != TripType.oneWay
                              ? () => _selectDate(context, 0, state, isReturn: true)
                              : null,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),

                // ── Passengers and Cabin Class ─────────────────────────────────
                InkWell(
                  onTap: () => _showPassengerSelection(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).dividerTheme.color ?? (Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade300)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.person_outline, color: Theme.of(context).brightness == Brightness.dark ? AppTheme.orangeOne : AppTheme.blueOne),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(tr('searchBox.travellersCabin'), style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade400 : Colors.grey.shade600, fontSize: 12)),
                              Text(
                                '${state.passengers.total} ${tr('searchBox.guest')}, ${tr('searchBox.${state.cabinClass.name.capitalize()}')}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.expand_more, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Search Button ──────────────────────────────────────────────
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppTheme.orangeOne,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: state.isValid
                      ? () {
                          final resultState = Provider.of<FlightResultStateService>(context, listen: false);
                          resultState.loadFlights(); // Non-blocking load
                          context.push('/flight-results');
                        }
                      : null,
                  child: Text(
                    tr('searchBox.search'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Builds one flight segment row (From / To / Date for multi-city).
  Widget _buildSegmentRow(BuildContext context, FlightSearchStateService state, int index) {
    final isMulti = state.tripType == TripType.multiCity;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isMulti) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${tr('searchBox.flights')} ${index + 1}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.blueOne),
                ),
                // Remove button per segment (not shown on the first two)
                if (state.segments.length > 2 && index >= 2)
                  IconButton(
                    icon: const Icon(Icons.close, size: 18, color: Colors.red),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => state.removeSegment(index),
                  ),
              ],
            ),
          ),
        ],
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).dividerTheme.color ?? Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              // Origin
              ListTile(
                dense: true,
                leading: Icon(Icons.flight_takeoff, color: Theme.of(context).brightness == Brightness.dark ? AppTheme.orangeOne : AppTheme.blueOne, size: 20),
                title: Text(
                  state.segments[index].origin?.name ?? tr('searchBox.leaving'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  state.segments[index].origin?.code ?? tr('searchBox.from'),
                  style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade400 : Colors.grey.shade600),
                ),
                onTap: () => _showAirportSearch(context, true, index),
                trailing: state.segments[index].origin != null
                    ? IconButton(
                        icon: Icon(Icons.swap_vert, color: Theme.of(context).brightness == Brightness.dark ? AppTheme.orangeOne : AppTheme.blueOne, size: 20),
                        tooltip: 'Swap',
                        onPressed: () => state.swapOriginDestination(index),
                      )
                    : null,
              ),
              const Divider(height: 1),
              // Destination
              ListTile(
                dense: true,
                leading: Icon(Icons.flight_land, color: Theme.of(context).brightness == Brightness.dark ? AppTheme.orangeOne : AppTheme.blueOne, size: 20),
                title: Text(
                  state.segments[index].destination?.name ?? tr('searchBox.arriving'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  state.segments[index].destination?.code ?? tr('searchBox.to'),
                  style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade400 : Colors.grey.shade600),
                ),
                onTap: () => _showAirportSearch(context, false, index),
              ),
            ],
          ),
        ),
        // Date picker for each multi-city leg
        if (isMulti) ...[
          const SizedBox(height: 6),
          _buildDateBox(
            label: tr('searchBox.departDate'),
            value: _formatDate(context, state.segments[index].departureDate),
            icon: Icons.calendar_today,
            onTap: () => _selectDate(context, index, state),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildDateBox({
    required String label,
    required String value,
    required IconData icon,
    VoidCallback? onTap,
    bool enabled = true,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).dividerTheme.color ?? (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade300)),
          borderRadius: BorderRadius.circular(8),
          color: !enabled ? (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100) : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: enabled ? (isDark ? AppTheme.orangeOne : AppTheme.blueOne) : Colors.grey),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}



// ─────────────────────────────────────────────────────────────────────────────
// Airport Search Modal
// ─────────────────────────────────────────────────────────────────────────────

/// Bottom sheet modal for searching and selecting airports.
class AirportSearchModal extends StatefulWidget {
  final bool isOrigin;
  final int segmentIndex;

  const AirportSearchModal({super.key, required this.isOrigin, required this.segmentIndex});

  @override
  State<AirportSearchModal> createState() => _AirportSearchModalState();
}

class _AirportSearchModalState extends State<AirportSearchModal> {
  final _searchController = TextEditingController();
  List<AirportResponse> _results = [];
  bool _isLoading = false;

  void _search(String query) async {
    if (query.trim().isEmpty) {
      if (mounted) {
        setState(() {
          _results = [];
        });
      }
      return;
    }
    if (query.length < 3) {
      if (mounted) {
        setState(() {
          _results = [];
        });
      }
      return;
    }
    setState(() => _isLoading = true);
    final state = Provider.of<FlightSearchStateService>(context, listen: false);
    final results = await state.searchAirports(query);
    if (mounted) {
      setState(() {
        _results = results;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isQueryEmpty = _searchController.text.trim().isEmpty;
    final List<AirportResponse> recommendedAirports = [];
    if (isQueryEmpty) {
      final lang = context.locale.languageCode;
      for (final json in initialRecommendedAirports) {
        recommendedAirports.add(AirportResponse.fromJson(json, lang));
      }
    }

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Handle bar
            Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.2) : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: tr('searchBox.placeholder'),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onChanged: _search,
                autofocus: true,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : isQueryEmpty
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                              child: Text(
                                tr('searchBox.recommendedAirports'),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Theme.of(context).brightness == Brightness.dark
                                      ? AppTheme.orangeOne
                                      : AppTheme.blueOne,
                                ),
                              ),
                            ),
                            Expanded(
                              child: ListView.separated(
                                itemCount: recommendedAirports.length,
                                separatorBuilder: (context, index) => const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final airport = recommendedAirports[index];
                                  return ListTile(
                                    leading: Container(
                                      width: 40, height: 40,
                                      decoration: BoxDecoration(
                                        color: AppTheme.blueOne.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(Icons.flight, color: Theme.of(context).brightness == Brightness.dark ? AppTheme.orangeOne : AppTheme.blueOne, size: 20),
                                    ),
                                    title: Text(airport.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    subtitle: Text(airport.country),
                                    trailing: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).brightness == Brightness.dark ? AppTheme.orangeOne : AppTheme.blueOne,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        airport.code,
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                      ),
                                    ),
                                    onTap: () {
                                      final state = Provider.of<FlightSearchStateService>(context, listen: false);
                                      if (widget.isOrigin) {
                                        state.updateSegmentOrigin(widget.segmentIndex, airport);
                                      } else {
                                        state.updateSegmentDestination(widget.segmentIndex, airport);
                                      }
                                      Navigator.pop(context);
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        )
                      : _results.isEmpty
                          ? Center(
                              child: Text(
                                _searchController.text.length < 3
                                    ? tr('searchBox.typeToSearch')
                                    : tr('searchBox.noAirports'),
                                style: const TextStyle(color: Colors.grey),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _results.length,
                              separatorBuilder: (context, index) => const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final airport = _results[index];
                                return ListTile(
                                  leading: Container(
                                    width: 40, height: 40,
                                    decoration: BoxDecoration(
                                      color: AppTheme.blueOne.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(Icons.flight, color: Theme.of(context).brightness == Brightness.dark ? AppTheme.orangeOne : AppTheme.blueOne, size: 20),
                                  ),
                                  title: Text(airport.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text(airport.country),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).brightness == Brightness.dark ? AppTheme.orangeOne : AppTheme.blueOne,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      airport.code,
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  ),
                                  onTap: () {
                                    final state = Provider.of<FlightSearchStateService>(context, listen: false);
                                    if (widget.isOrigin) {
                                      state.updateSegmentOrigin(widget.segmentIndex, airport);
                                    } else {
                                      state.updateSegmentDestination(widget.segmentIndex, airport);
                                    }
                                    Navigator.pop(context);
                                  },
                                );
                              },
                            ),
            ),
            SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Passenger Selection Modal
// ─────────────────────────────────────────────────────────────────────────────

class PassengerSelectionModal extends StatefulWidget {
  const PassengerSelectionModal({super.key});

  @override
  State<PassengerSelectionModal> createState() => _PassengerSelectionModalState();
}

class _PassengerSelectionModalState extends State<PassengerSelectionModal> {
  int _adults = 1;
  int _children = 0;
  int _infants = 0;
  CabinClass _cabinClass = CabinClass.economy;

  @override
  void initState() {
    super.initState();
    final state = Provider.of<FlightSearchStateService>(context, listen: false);
    _adults = state.passengers.adults;
    _children = state.passengers.children;
    _infants = state.passengers.infants;
    _cabinClass = state.cabinClass;
  }

  void _apply() {
    final state = Provider.of<FlightSearchStateService>(context, listen: false);
    state.updatePassengers(_adults, _children, _infants);
    state.setCabinClass(_cabinClass);
    Navigator.pop(context);
  }

  Widget _buildCounter(String title, String subtitle, int value, VoidCallback onDecrement, VoidCallback onIncrement) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(subtitle, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            ],
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.remove_circle_outline,
                    color: value <= 0 ? Colors.grey.shade300 : AppTheme.blueOne),
                onPressed: onDecrement,
              ),
              SizedBox(
                width: 28,
                child: Text('$value',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline, color: AppTheme.orangeOne),
                onPressed: onIncrement,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
      ),
      padding: EdgeInsets.only(
        top: 12, left: 24, right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.2) : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text(tr('searchBox.passengers'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildCounter(tr('searchBox.adult'), '12+ years', _adults,
            () => setState(() { if (_adults > 1) _adults--; }),
            () => setState(() { if (_adults + _children < 9) _adults++; }),
          ),
          _buildCounter(tr('searchBox.child'), '2 - 11 years', _children,
            () => setState(() { if (_children > 0) _children--; }),
            () => setState(() { if (_adults + _children < 9) _children++; }),
          ),
          _buildCounter(tr('searchBox.infant'), 'Under 2 years', _infants,
            () => setState(() { if (_infants > 0) _infants--; }),
            () => setState(() { if (_infants < _adults) _infants++; }),
          ),
          const Divider(height: 32),
          Text(tr('flight-result.cabin'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: CabinClass.values.map((c) {
              final labels = {
                CabinClass.economy: tr('searchBox.Economy'),
                CabinClass.premiumEconomy: tr('searchBox.PremiumEconomy'),
                CabinClass.business: tr('searchBox.Business'),
                CabinClass.first: tr('searchBox.First'),
              };
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return ChoiceChip(
                label: Text(labels[c]!),
                selected: _cabinClass == c,
                selectedColor: isDark ? AppTheme.orangeOne : AppTheme.blueOne,
                backgroundColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
                labelStyle: TextStyle(
                    color: _cabinClass == c 
                        ? Colors.white 
                        : (isDark ? Colors.white70 : Colors.black87)),
                onSelected: (selected) {
                  if (selected) setState(() => _cabinClass = c);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _apply,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.orangeOne,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(tr('searchBox.done'), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}


