import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/services/flight_result_state_service.dart';
import '../../../models/flight_result_models.dart';
import '../../../core/services/global_state_service.dart';
import '../../../core/theme/app_theme.dart';

class FlightDetailsModal extends StatefulWidget {
  final AirItinerary itinerary;

  const FlightDetailsModal({super.key, required this.itinerary});

  @override
  State<FlightDetailsModal> createState() => _FlightDetailsModalState();
}

class _FlightDetailsModalState extends State<FlightDetailsModal> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<FlightResultStateService>();
      state.loadBrandedFares(widget.itinerary);
      state.loadFareRules(widget.itinerary);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;

    return DefaultTabController(
      length: 3,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(tr('flightDetails.title'), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
            ),
            TabBar(
              labelColor: primaryColor,
              unselectedLabelColor: isDark ? Colors.white38 : Colors.grey,
              indicatorColor: AppTheme.orangeOne,
              indicatorWeight: 3,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold),
              tabs: [
                Tab(text: tr('flightDetails.headers.details')),
                Tab(text: tr('flightDetails.headers.fareRules')),
                Tab(text: tr('flightDetails.headers.baggage')),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _DetailsTab(itinerary: widget.itinerary),
                  _FareRulesTab(itinerary: widget.itinerary),
                  _BaggageTab(itinerary: widget.itinerary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsTab extends StatelessWidget {
  final AirItinerary itinerary;
  const _DetailsTab({required this.itinerary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: itinerary.allJourney.flights.length,
      itemBuilder: (context, journeyIndex) {
        final journey = itinerary.allJourney.flights[journeyIndex];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: primaryColor.withValues(alpha: 0.1), shape: BoxShape.circle),
                    child: Icon(journeyIndex == 0 ? Icons.flight_takeoff : Icons.flight_land, color: primaryColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    journeyIndex == 0 ? tr('flightDetails.outbound') : tr('flightDetails.inbound'),
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: primaryColor),
                  ),
                ],
              ),
            ),
            ...journey.flightDTO.asMap().entries.map((entry) {
              final flightIndex = entry.key;
              final flight = entry.value;
              final isLastFlight = flightIndex == journey.flightDTO.length - 1;
              return Column(
                children: [
                  _FlightSegmentRow(flight: flight),
                  if (!isLastFlight) _LayoverRow(layoverTime: flight.transitTime),
                ],
              );
            }),
            if (journeyIndex < itinerary.allJourney.flights.length - 1)
              const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Divider(thickness: 1.5)),
          ],
        );
      },
    );
  }
}

class _FlightSegmentRow extends StatelessWidget {
  final FlightDTO flight;
  const _FlightSegmentRow({required this.flight});

  String _formatDuration(num minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark
            ? null
            : [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
        border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Image.network(
                  flight.flightAirline.airlineLogo,
                  width: 40, height: 40,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.flight, size: 40, color: Colors.grey),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(flight.flightAirline.airlineName, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                    Text('${flight.flightInfo?.flightNumber ?? ""} • ${flight.flightInfo?.cabinClass ?? ""}', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _TimeCol(time: flight.deptTime, code: flight.departureTerminalAirport.airportCode, theme: theme, align: CrossAxisAlignment.start),
              Expanded(
                child: Column(
                  children: [
                    Icon(Icons.more_horiz, color: primaryColor),
                    Text(_formatDuration(flight.durationPerLeg), style: theme.textTheme.bodySmall?.copyWith(color: primaryColor, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              _TimeCol(time: flight.landTime, code: flight.arrivalTerminalAirport.airportCode, theme: theme, align: CrossAxisAlignment.end),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          _AirportInfo(city: flight.departureTerminalAirport.cityName, airport: flight.departureTerminalAirport.airportName, icon: Icons.location_on_outlined),
          const Padding(padding: EdgeInsets.symmetric(vertical: 4), child: Icon(Icons.arrow_downward, size: 16, color: Colors.grey)),
          _AirportInfo(city: flight.arrivalTerminalAirport.cityName, airport: flight.arrivalTerminalAirport.airportName, icon: Icons.location_on),
        ],
      ),
    );
  }
}

class _TimeCol extends StatelessWidget {
  final String time;
  final String code;
  final ThemeData theme;
  final CrossAxisAlignment align;
  const _TimeCol({required this.time, required this.code, required this.theme, required this.align});

  @override
  Widget build(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;

    return Column(
      crossAxisAlignment: align,
      children: [
        Text(time, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: primaryColor)),
        Text(code, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.grey)),
      ],
    );
  }
}

class _AirportInfo extends StatelessWidget {
  final String city;
  final String airport;
  final IconData icon;
  const _AirportInfo({required this.city, required this.airport, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 4),
        Flexible(child: Text('$city ($airport)', style: const TextStyle(fontSize: 12, color: Colors.grey), textAlign: TextAlign.center, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}

class _LayoverRow extends StatelessWidget {
  final String layoverTime;
  const _LayoverRow({required this.layoverTime});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.orange.withValues(alpha: 0.3))),
            child: Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: Colors.orange),
                const SizedBox(width: 6),
                Text('${tr('flightDetails.layover')}: $layoverTime', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FareRulesTab extends StatefulWidget {
  final AirItinerary itinerary;
  const _FareRulesTab({required this.itinerary});

  @override
  State<_FareRulesTab> createState() => _FareRulesTabState();
}

class _FareRulesTabState extends State<_FareRulesTab> {
  bool _showRules = false;

  double _getAdultTotalFare(PassengerFareBreakDownDTO pax) {
    final baseFareIndex = pax.flightFaresDTOs.indexWhere((f) => f.fareType.toLowerCase() == 'basefare');
    final baseFare = baseFareIndex != -1 ? pax.flightFaresDTOs[baseFareIndex].fareAmount : 0.0;
    if (pax.passengerType != 'ADT') return baseFare.toDouble();
    final mValue = widget.itinerary.itinTotalFare.mValue ?? 0;
    final markupPerPax = mValue / pax.passengerQuantity;
    return (markupPerPax + baseFare).toDouble();
  }

  double _getTotalTaxFare() {
    double total = 0;
    for (var pax in widget.itinerary.passengerFareBreakDownDTOs) {
      if (pax.flightFaresDTOs.length > 3) total += pax.flightFaresDTOs[3].fareAmount * pax.passengerQuantity;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FlightResultStateService>();
    final globalState = context.read<GlobalStateService>();
    if (state.isFareRulesLoading) return const Center(child: CircularProgressIndicator());

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _SectionHeader(title: tr('flightDetails.fareRules.fareBreakup')),
        _StyledTable(
          headers: [tr('flightDetails.fareRules.baseFare'), ''],
          rows: [
            ...widget.itinerary.passengerFareBreakDownDTOs.map((pax) {
              final singleFare = _getAdultTotalFare(pax);
              return [
                '${pax.passengerQuantity} x ${tr("passengers.${_getPaxKey(pax.passengerType)}")} (${globalState.formatPrice(singleFare, currencyCode: widget.itinerary.itinTotalFare.currencyCode)})',
                globalState.formatPrice(singleFare * pax.passengerQuantity, currencyCode: widget.itinerary.itinTotalFare.currencyCode)
              ];
            }),
            [tr('flightDetails.fareRules.taxesFees'), globalState.formatPrice(_getTotalTaxFare(), currencyCode: widget.itinerary.itinTotalFare.currencyCode)],
            if ((widget.itinerary.itinTotalFare.dValue ?? 0) > 0)
              [tr('flightDetails.fareRules.discount'), '-${globalState.formatPrice(widget.itinerary.itinTotalFare.dValue!.toDouble(), currencyCode: widget.itinerary.itinTotalFare.currencyCode)}'],
            [tr('flightDetails.fareRules.totalPrice'), globalState.formatPrice(widget.itinerary.itinTotalFare.amount.toDouble(), currencyCode: widget.itinerary.itinTotalFare.currencyCode)],
          ],
          isLastRowBold: true,
        ),
        const SizedBox(height: 32),
        _SectionHeader(title: tr('flightDetails.fareRules.fareRules'), subtitle: tr('flightDetails.fareRules.cancellationFee')),
        _buildPenaltyTable(globalState, widget.itinerary.passengerFareBreakDownDTOs[0].cancelPenaltyDTOs),
        const SizedBox(height: 32),
        _SectionHeader(title: tr('flightDetails.fareRules.dateChangeFee')),
        _buildPenaltyTable(globalState, widget.itinerary.passengerFareBreakDownDTOs[0].changePenaltyDTOs),
        const SizedBox(height: 16),
        Text(tr('flightDetails.fareRules.allChangesNote'), style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 24),
        _ToggleRulesButton(show: _showRules, onTap: () => setState(() => _showRules = !_showRules)),
        if (_showRules) _LegacyRules(state: state),
        const SizedBox(height: 24),
        Text(tr('flightDetails.fareRules.pleaseNote'), style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 8),
        Text(tr('flightDetails.fareRules.airlinePolicyNote'), style: const TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic)),
      ],
    );
  }

  Widget _buildPenaltyTable(GlobalStateService globalState, List<Penalty> penalties) {
    if (penalties.isEmpty) return Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(tr('flightDetails.fareRules.notAvaliable'), style: const TextStyle(color: Colors.red)));
    return _StyledTable(
      headers: [tr('flightDetails.fareRules.sector'), tr('flightDetails.fareRules.airlineFee')],
      rows: [
        ...penalties.map((p) => [p.sector.replaceAll(',', '\n'), '${globalState.formatPrice(p.price.toDouble(), currencyCode: p.currency)} ${tr("flightDetails.fareRules.perPassenger")}']),
        [tr('flightDetails.fareRules.adminCharges'), tr('flightDetails.fareRules.notAvaliable')],
      ],
    );
  }

  String _getPaxKey(String type) {
    if (type == 'ADT') return 'adult';
    if (type == 'CHD') return 'child';
    if (type == 'INF') return 'infant';
    return type.toLowerCase();
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  const _SectionHeader({required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: primaryColor)),
        if (subtitle != null) ...[const SizedBox(height: 4), Text(subtitle!, style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w600))],
        const SizedBox(height: 8),
        Divider(color: primaryColor, thickness: 2),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _StyledTable extends StatelessWidget {
  final List<String> headers;
  final List<List<String>> rows;
  final bool isLastRowBold;
  const _StyledTable({required this.headers, required this.rows, this.isLastRowBold = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;

    return Table(
      border: TableBorder.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade300),
      children: [
        TableRow(
          decoration: BoxDecoration(color: primaryColor),
          children: headers.map((h) => Padding(padding: const EdgeInsets.all(10), child: Text(h, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)))).toList(),
        ),
        ...rows.asMap().entries.map((entry) {
          final index = entry.key;
          final row = entry.value;
          final isBold = isLastRowBold && index == rows.length - 1;
          final isStriped = index % 2 != 0;
          return TableRow(
            decoration: BoxDecoration(
              color: isStriped 
                  ? (isDark ? Colors.white.withValues(alpha: 0.02) : Colors.grey.shade50) 
                  : (isDark ? Colors.transparent : Colors.white),
            ),
            children: row.map((cell) => Padding(
              padding: const EdgeInsets.all(10), 
              child: Text(
                cell, 
                style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal, 
                  fontSize: isBold ? 15 : 13, 
                  color: isBold 
                      ? primaryColor 
                      : (isDark ? Colors.white70 : Colors.black87),
                ),
              ),
            )).toList(),
          );
        }),
      ],
    );
  }
}

class _ToggleRulesButton extends StatelessWidget {
  final bool show;
  final VoidCallback onTap;
  const _ToggleRulesButton({required this.show, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(border: Border.all(color: primaryColor), borderRadius: BorderRadius.circular(8)),
        child: Center(child: Text(show ? tr('flight-result.hideRules') : tr('flight-result.showRules'), style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold))),
      ),
    );
  }
}

class _LegacyRules extends StatelessWidget {
  final FlightResultStateService state;
  const _LegacyRules({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;

    if (state.fareRulesResponse == null || state.fareRulesResponse!.fares.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
    return Column(
      children: state.fareRulesResponse!.fares.map((ruleSet) => Card(
        margin: const EdgeInsets.only(top: 16),
        elevation: 0, 
        shape: RoundedRectangleBorder(
          side: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200), 
          borderRadius: BorderRadius.circular(12),
        ),
        child: ExpansionTile(
          title: Text('${ruleSet.departureCountry} - ${ruleSet.arrivalCountry}', style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor)),
          children: [
            _RuleSubSection(title: tr('passengers.adult'), rules: ruleSet.adtRules),
            if (ruleSet.cnnRules.isNotEmpty) _RuleSubSection(title: tr('passengers.child'), rules: ruleSet.cnnRules),
            if (ruleSet.infRules.isNotEmpty) _RuleSubSection(title: tr('passengers.infant'), rules: ruleSet.infRules),
          ],
        ),
      )).toList(),
    );
  }
}

class _RuleSubSection extends StatelessWidget {
  final String title;
  final List<FareRule> rules;
  const _RuleSubSection({required this.title, required this.rules});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      color: isDark ? Colors.white.withValues(alpha: 0.02) : Colors.grey.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.orangeOne)),
          const SizedBox(height: 8),
          ...rules.map((rule) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(rule.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 4),
              Text(rule.fareRule, style: TextStyle(fontSize: 11, color: isDark ? Colors.white70 : Colors.black87)),
              const Divider(),
            ],
          )),
        ],
      ),
    );
  }
}

class _BaggageTab extends StatelessWidget {
  final AirItinerary itinerary;
  const _BaggageTab({required this.itinerary});

  String _formatBaggageValue(String raw) {
    final parts = raw.split(' ');
    if (parts.length < 2) return raw;
    final count = int.tryParse(parts[0]) ?? 0;
    return (parts[1] == 'Kilograms') ? '${count ~/ 7}' : '$count';
  }

  String _getUnit(String raw) {
    final parts = raw.split(' ');
    return (parts.length >= 2 && parts[1] == 'Kilograms') ? 'KGs' : 'PCs';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;

    final baggage = itinerary.baggageInformation.isNotEmpty ? itinerary.baggageInformation[0] : null;
    if (baggage == null) return Center(child: Text(tr('flightDetails.noBaggage')));

    return ListView(
      padding: const EdgeInsets.all(25),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.cardColor, 
            border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200), 
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BaggageColumn(
                    headerIcon: Icons.check_circle, headerColor: Colors.green, headerText: tr('flightDetails.baggage.included'),
                    items: [
                      _BaggageItemRow(label: tr('flightDetails.baggage.adultItems'), value: '${_formatBaggageValue(baggage.baggage)} ${_getUnit(baggage.baggage)}'),
                      if (baggage.childBaggage != null) _BaggageItemRow(label: tr('flightDetails.baggage.childItems'), value: '${_formatBaggageValue(baggage.childBaggage!)} ${_getUnit(baggage.childBaggage!)}'),
                      if (baggage.infantBaggage != null) _BaggageItemRow(label: tr('flightDetails.baggage.infantItems'), value: '${_formatBaggageValue(baggage.infantBaggage!)} ${_getUnit(baggage.infantBaggage!)}'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _BaggageColumn(
                    headerIcon: Icons.cancel_outlined, headerColor: isDark ? Colors.white70 : Colors.black, headerText: tr('flightDetails.baggage.notPossible'),
                    items: [
                      Text(tr('flightDetails.baggage.baggageType'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.05), 
                          borderRadius: BorderRadius.circular(8), 
                          border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
                        ),
                        child: Text(tr('flightDetails.baggage.message'), style: TextStyle(fontSize: 12, color: primaryColor)),
                      ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20), 
                child: Divider(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.luggage, color: primaryColor, size: 28),
                  const SizedBox(width: 12),
                  Text('${_formatBaggageValue(baggage.baggage)} ${_getUnit(baggage.baggage)}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryColor)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(tr('flightDetails.baggage.note'), style: const TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic)),
      ],
    );
  }
}

class _BaggageColumn extends StatelessWidget {
  final IconData headerIcon;
  final Color headerColor;
  final String headerText;
  final List<Widget> items;
  const _BaggageColumn({required this.headerIcon, required this.headerColor, required this.headerText, required this.items});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(headerIcon, size: 18, color: headerColor),
            const SizedBox(width: 6),
            Expanded(child: Text(headerText, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: primaryColor))),
          ],
        ),
        const SizedBox(height: 16),
        ...items,
      ],
    );
  }
}

class _BaggageItemRow extends StatelessWidget {
  final String label;
  final String value;
  const _BaggageItemRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? AppTheme.orangeOne : AppTheme.blueOne;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: primaryColor)),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }
}
