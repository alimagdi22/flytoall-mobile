import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/services/flight_result_state_service.dart';
import '../../../core/theme/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';

class FlightFilterModal extends StatefulWidget {
  const FlightFilterModal({super.key});

  @override
  State<FlightFilterModal> createState() => _FlightFilterModalState();
}

class _FlightFilterModalState extends State<FlightFilterModal> {
  late SortType _selectedSort;
  late double _currentMinPrice;
  late double _currentMaxPrice;
  late List<int> _allowedStops;
  late List<String> _allowedAirlines;
  late bool? _isRefundable;
  late double _maxDuration;
  late bool _sameAirline;
  late bool _overnight;

  late RangeValues _outboundDept;
  late RangeValues _outboundArr;
  late RangeValues _returnDept;
  late RangeValues _returnArr;

  bool _isRoundTrip = false;

  @override
  void initState() {
    super.initState();
    final state = Provider.of<FlightResultStateService>(context, listen: false);
    _selectedSort = state.currentSort;
    _currentMinPrice = state.filters.minPrice;
    _currentMaxPrice = state.filters.maxPrice;
    _allowedStops = List.from(state.filters.allowedStops);
    _allowedAirlines = List.from(state.filters.allowedAirlines);
    _isRefundable = state.filters.isRefundable;
    _maxDuration = state.filters.maxDuration;
    _sameAirline = state.filters.sameAirline;
    _overnight = state.filters.overnight;

    _outboundDept = RangeValues(state.filters.minOutboundDept, state.filters.maxOutboundDept);
    _outboundArr = RangeValues(state.filters.minOutboundArr, state.filters.maxOutboundArr);
    _returnDept = RangeValues(state.filters.minReturnDept, state.filters.maxReturnDept);
    _returnArr = RangeValues(state.filters.minReturnArr, state.filters.maxReturnArr);

    _isRoundTrip = state.response?.searchCriteria?.flightType == 'RoundTrip';
  }

  void _apply() {
    final state = Provider.of<FlightResultStateService>(context, listen: false);
    state.setSortType(_selectedSort);
    state.filters.minPrice = _currentMinPrice;
    state.filters.maxPrice = _currentMaxPrice;
    state.filters.allowedStops = _allowedStops;
    state.filters.allowedAirlines = _allowedAirlines;
    state.filters.isRefundable = _isRefundable;
    state.filters.maxDuration = _maxDuration;
    state.filters.sameAirline = _sameAirline;
    state.filters.overnight = _overnight;

    state.filters.minOutboundDept = _outboundDept.start;
    state.filters.maxOutboundDept = _outboundDept.end;
    state.filters.minOutboundArr = _outboundArr.start;
    state.filters.maxOutboundArr = _outboundArr.end;

    state.filters.minReturnDept = _returnDept.start;
    state.filters.maxReturnDept = _returnDept.end;
    state.filters.minReturnArr = _returnArr.start;
    state.filters.maxReturnArr = _returnArr.end;

    state.applyFilters();
    Navigator.pop(context);
  }

  String _minutesToTime(double minutes) {
    final h = (minutes / 60).floor();
    final m = (minutes % 60).round();
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  String _formatDuration(double minutes) {
    final h = (minutes / 60).floor();
    final m = (minutes % 60).round();
    return '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<FlightResultStateService>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12, bottom: 4),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.2) : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr('flight-result.filterAndSort'),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: primaryColor,
                    letterSpacing: -0.5,
                  ),
                ),
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, color: Colors.grey, size: 18),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
                // Sort Section
                _buildSectionTitle(tr('flight-result.sortBy')),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildSortChip(SortType.cheapest, tr('flight-result.cheapest'), primaryColor),
                      const SizedBox(width: 8),
                      _buildSortChip(SortType.shortest, tr('flight-result.fastest'), primaryColor),
                      const SizedBox(width: 8),
                      _buildSortChip(SortType.experience, tr('flight-result.best'), primaryColor),
                      const SizedBox(width: 8),
                      _buildSortChip(SortType.departureEarliest, tr('flight-result.earliest'), primaryColor),
                      const SizedBox(width: 8),
                      _buildSortChip(SortType.departureLatest, tr('flight-result.latest'), primaryColor),
                    ],
                  ),
                ),

                _buildStyledDivider(),

                // Price Section
                _buildSectionTitle(tr('flight-result.priceRange')),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_currentMinPrice.toInt()} ${state.response?.searchCriteria?.currency ?? ""}', 
                      style: TextStyle(fontWeight: FontWeight.w800, color: primaryColor, fontSize: 15),
                    ),
                    Text(
                      '${_currentMaxPrice.toInt()} ${state.response?.searchCriteria?.currency ?? ""}', 
                      style: TextStyle(fontWeight: FontWeight.w800, color: primaryColor, fontSize: 15),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 6,
                    activeTrackColor: primaryColor,
                    inactiveTrackColor: isDark ? Colors.white10 : Colors.grey.shade100,
                    thumbColor: primaryColor,
                    overlayColor: primaryColor.withValues(alpha: 0.12),
                    rangeThumbShape: const RoundRangeSliderThumbShape(enabledThumbRadius: 10, pressedElevation: 6),
                  ),
                  child: RangeSlider(
                    values: RangeValues(_currentMinPrice, _currentMaxPrice),
                    min: state.absMinPrice,
                    max: state.absMaxPrice,
                    divisions: 200,
                    onChanged: (val) => setState(() {
                      _currentMinPrice = val.start;
                      _currentMaxPrice = val.end;
                    }),
                  ),
                ),

                _buildStyledDivider(),

                // Stops Section
                _buildSectionTitle(tr('flight-result.stops')),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildStopChip(0, tr('flight-result.directOnly'), primaryColor),
                    const SizedBox(width: 8),
                    _buildStopChip(1, tr('flight-result.oneStop'), primaryColor),
                    const SizedBox(width: 8),
                    _buildStopChip(2, tr('flight-result.twoPlusStops'), primaryColor),
                  ],
                ),

                _buildStyledDivider(),

                // Refundability Section
                _buildSectionTitle(tr('flight-result.Refundability')),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildRefundChip(null, tr('header.home'), primaryColor), // "All"
                    const SizedBox(width: 8),
                    _buildRefundChip(true, tr('flight-result.refundable'), primaryColor),
                    const SizedBox(width: 8),
                    _buildRefundChip(false, tr('flight-result.nonRefundable'), primaryColor),
                  ],
                ),

                _buildStyledDivider(),

                // Extra Toggles
                _buildSectionTitle(tr('flight-result.found')), // Options
                const SizedBox(height: 12),
                _buildSwitchCard(
                  title: tr('flight-result.sameAirline'),
                  value: _sameAirline,
                  onChanged: (val) => setState(() => _sameAirline = val),
                  primaryColor: primaryColor,
                ),
                _buildSwitchCard(
                  title: tr('flight-result.overnight'),
                  value: _overnight,
                  onChanged: (val) => setState(() => _overnight = val),
                  primaryColor: primaryColor,
                ),

                _buildStyledDivider(),

                // Duration Section
                _buildSectionTitle(tr('flight-result.maxDuration')),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_formatDuration(state.filters.maxDuration), style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                    Text(_formatDuration(_maxDuration), style: TextStyle(fontWeight: FontWeight.w800, color: primaryColor)),
                  ],
                ),
                const SizedBox(height: 8),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 6,
                    activeTrackColor: primaryColor,
                    inactiveTrackColor: isDark ? Colors.white10 : Colors.grey.shade100,
                    thumbColor: primaryColor,
                    overlayColor: primaryColor.withValues(alpha: 0.12),
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10, pressedElevation: 6),
                  ),
                  child: Slider(
                    value: _maxDuration,
                    min: 0,
                    max: state.absMaxDuration,
                    divisions: 100,
                    onChanged: (val) => setState(() => _maxDuration = val),
                  ),
                ),

                _buildStyledDivider(),

                // Outbound Schedules
                _buildSectionTitle('${tr('flight-result.outbound')} - ${tr('flight-result.departureTime')}'),
                _buildTimeSlider(_outboundDept, (val) => setState(() => _outboundDept = val), primaryColor),
                const SizedBox(height: 16),
                _buildSectionTitle('${tr('flight-result.outbound')} - ${tr('flight-result.arrivalTime')}'),
                _buildTimeSlider(_outboundArr, (val) => setState(() => _outboundArr = val), primaryColor),

                if (_isRoundTrip) ...[
                  _buildStyledDivider(),
                  _buildSectionTitle('${tr('flight-result.return')} - ${tr('flight-result.departureTime')}'),
                  _buildTimeSlider(_returnDept, (val) => setState(() => _returnDept = val), primaryColor),
                  const SizedBox(height: 16),
                  _buildSectionTitle('${tr('flight-result.return')} - ${tr('flight-result.arrivalTime')}'),
                  _buildTimeSlider(_returnArr, (val) => setState(() => _returnArr = val), primaryColor),
                ],

                _buildStyledDivider(),

                // Airlines Section
                _buildSectionTitle(tr('flight-result.airlines')),
                const SizedBox(height: 12),
                ...state.availableAirlines.map((code) => _buildAirlineCheckboxCard(
                  title: state.airlineNames[code] ?? code,
                  value: _allowedAirlines.contains(code),
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        _allowedAirlines.add(code);
                      } else {
                        _allowedAirlines.remove(code);
                      }
                    });
                  },
                  primaryColor: primaryColor,
                )),

                const SizedBox(height: 40),
              ],
            ),
          ),

          // Bottom Buttons
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, -8),
                )
              ],
              border: Border(
                top: BorderSide(
                  color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(
                        color: isDark ? Colors.white.withValues(alpha: 0.2) : Colors.grey.shade300,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      backgroundColor: Colors.transparent,
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedSort = SortType.cheapest;
                        _currentMinPrice = state.absMinPrice;
                        _currentMaxPrice = state.absMaxPrice;
                        _allowedStops = [0, 1, 2];
                        _allowedAirlines = List.from(state.availableAirlines);
                        _isRefundable = null;
                        _maxDuration = state.absMaxDuration;
                        _sameAirline = false;
                        _overnight = false;
                        _outboundDept = const RangeValues(0, 1440);
                        _outboundArr = const RangeValues(0, 1440);
                        _returnDept = const RangeValues(0, 1440);
                        _returnArr = const RangeValues(0, 1440);
                      });
                    },
                    child: Text(
                      tr('flight-result.reset'),
                      style: TextStyle(
                        color: isDark ? Colors.white : AppTheme.blueOne,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.orangeOne.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.orangeOne,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      onPressed: _apply,
                      child: Text(
                        tr('flight-result.apply'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w900,
        color: Theme.of(context).colorScheme.onSurface,
        letterSpacing: -0.3,
      ),
    );
  }

  Widget _buildStyledDivider() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      height: 1.5,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [Colors.white10, Colors.white.withValues(alpha: 0.02), Colors.transparent]
              : [Colors.grey.shade200, Colors.grey.shade50, Colors.transparent],
        ),
      ),
    );
  }

  Widget _buildSortChip(SortType type, String label, Color primaryColor) {
    final isSelected = _selectedSort == type;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) setState(() => _selectedSort = type);
      },
      selectedColor: primaryColor,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
        fontSize: 13,
      ),
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.grey.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? primaryColor
              : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200),
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildStopChip(int stop, String label, Color primaryColor) {
    final isSelected = _allowedStops.contains(stop);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        setState(() {
          if (val) {
            _allowedStops.add(stop);
          } else {
            if (_allowedStops.length > 1) _allowedStops.remove(stop);
          }
        });
      },
      selectedColor: primaryColor,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
        fontSize: 13,
      ),
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.grey.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? primaryColor
              : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200),
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildRefundChip(bool? value, String label, Color primaryColor) {
    final isSelected = _isRefundable == value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) setState(() => _isRefundable = value);
      },
      selectedColor: primaryColor,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
        fontSize: 13,
      ),
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.grey.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? primaryColor
              : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200),
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildSwitchCard({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color primaryColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.05 : 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SwitchListTile(
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        value: value,
        activeThumbColor: Colors.white,
        activeTrackColor: primaryColor,
        inactiveThumbColor: Colors.grey.shade400,
        inactiveTrackColor: isDark ? Colors.white12 : Colors.grey.shade200,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildAirlineCheckboxCard({
    required String title,
    required bool value,
    required ValueChanged<bool?> onChanged,
    required Color primaryColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200,
          width: 1.5,
        ),
      ),
      child: CheckboxListTile(
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        value: value,
        activeColor: primaryColor,
        checkColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildTimeSlider(RangeValues values, Function(RangeValues) onChanged, Color primaryColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_minutesToTime(values.start), style: TextStyle(fontWeight: FontWeight.w800, color: primaryColor, fontSize: 13)),
              Text(_minutesToTime(values.end), style: TextStyle(fontWeight: FontWeight.w800, color: primaryColor, fontSize: 13)),
            ],
          ),
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 6,
            activeTrackColor: primaryColor,
            inactiveTrackColor: isDark ? Colors.white10 : Colors.grey.shade100,
            thumbColor: primaryColor,
            overlayColor: primaryColor.withValues(alpha: 0.12),
            rangeThumbShape: const RoundRangeSliderThumbShape(enabledThumbRadius: 10, pressedElevation: 6),
          ),
          child: RangeSlider(
            values: values,
            min: 0,
            max: 1440,
            divisions: 48, // Every 30 mins
            onChanged: (val) => onChanged(val),
          ),
        ),
      ],
    );
  }
}
