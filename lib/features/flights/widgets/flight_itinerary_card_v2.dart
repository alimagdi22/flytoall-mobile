import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/flight_result_models.dart';
import '../../../core/services/global_state_service.dart';
import 'flight_details_modal.dart';

/// The main card displayed in the Flight Results list.
class FlightItineraryCard extends StatefulWidget {
  final List<AirItinerary> group;

  const FlightItineraryCard({super.key, required this.group});

  @override
  State<FlightItineraryCard> createState() => _FlightItineraryCardState();
}

class _FlightItineraryCardState extends State<FlightItineraryCard> {
  bool _showMore = false;

  @override
  Widget build(BuildContext context) {
    final visibleItems = _showMore ? widget.group : [widget.group.first];
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.fastOutSlowIn,
      alignment: Alignment.topCenter,
      child: Column(
        children: [
          ...visibleItems.asMap().entries.map((entry) {
            final i = entry.key;
            final itinerary = entry.value;
            return _ItineraryItem(
              itinerary: itinerary,
              showMoreToggle: i == 0 && widget.group.length > 1,
              onMoreToggle: () => setState(() => _showMore = !_showMore),
              isMoreExpanded: _showMore,
              moreCount: widget.group.length - 1,
            );
          }),
        ],
      ),
    );
  }
}

class _ItineraryItem extends StatefulWidget {
  final AirItinerary itinerary;
  final bool showMoreToggle;
  final VoidCallback? onMoreToggle;
  final bool isMoreExpanded;
  final int moreCount;

  const _ItineraryItem({
    required this.itinerary,
    required this.showMoreToggle,
    this.onMoreToggle,
    required this.isMoreExpanded,
    required this.moreCount,
  });

  @override
  State<_ItineraryItem> createState() => _ItineraryItemState();
}

class _ItineraryItemState extends State<_ItineraryItem> {
  void _showFlightDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FlightDetailsModal(itinerary: widget.itinerary),
    );
  }

  String _formatDuration(num minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return '$h${tr('flight-result.h')} $m${tr('flight-result.m')}';
  }

  String _formatTime(String time) {
    final parts = time.split(':');
    if (parts.length >= 2) return '${parts[0]}:${parts[1]}';
    return time;
  }

  String _stopsLabel(int stops) {
    if (stops == 0) return tr('flight-result.direct');
    if (stops == 1) return '1 ${tr('flight-result.stop')}';
    return '$stops ${tr('flight-result.stops')}';
  }

  Color _stopsColor(int stops) {
    if (stops == 0) return Colors.green;
    if (stops == 1) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final itinerary = widget.itinerary;
    final flights = itinerary.allJourney.flights;
    final globalState = Provider.of<GlobalStateService>(context);

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A2740) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Flight legs
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              children: [
                ...flights.asMap().entries.map((entry) {
                  final legIndex = entry.key;
                  final flight = entry.value;
                  return _buildLegRow(
                    context,
                    flight,
                    legIndex,
                    flights.length,
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // More flights at same price button
          if (widget.showMoreToggle)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: widget.onMoreToggle,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: AppTheme.orangeOne.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.orangeOne, width: 1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.isMoreExpanded
                            ? tr('flight-result.showLess')
                            : '+{${widget.moreCount}} ${tr('flight-result.moreFlightsAtSamePrice')}',
                        style: const TextStyle(
                          color: AppTheme.orangeOne,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        widget.isMoreExpanded
                            ? Icons.expand_less
                            : Icons.expand_more,
                        color: AppTheme.orangeOne,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          const SizedBox(height: 12),

          // Baggage + Refundable + Price row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (itinerary.baggageInformation.isNotEmpty)
                        Row(
                          children: [
                            Icon(
                              itinerary.baggageInformation[0].baggage.contains(
                                    '0',
                                  )
                                  ? Icons.luggage_outlined
                                  : Icons.luggage,
                              size: 14,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              itinerary.baggageInformation[0].baggage,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 2),
                      Text(
                        itinerary.isRefundable
                            ? tr('flight-result.refundable')
                            : tr('flight-result.nonRefundable'),
                        style: TextStyle(
                          fontSize: 12,
                          color: itinerary.isRefundable
                              ? Colors.green
                              : Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  globalState.formatPrice(
                    itinerary.itinTotalFare.amount.toDouble(),
                    currencyCode: itinerary.itinTotalFare.currencyCode,
                  ),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: isDark
                        ? AppTheme.blueOne.withValues(alpha: 0.9)
                        : AppTheme.blueOne,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Footer: More Details + SELECT button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.grey.shade200,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // More Details link
                GestureDetector(
                  onTap: () => _showFlightDetails(context),
                  child: Row(
                    children: [
                      Text(
                        tr('flight-result.flightDetails'),
                        style: TextStyle(
                          color: isDark
                              ? Colors.grey.shade300
                              : AppTheme.blueOne,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      Icon(
                        Icons.expand_more,
                        color: isDark ? Colors.grey.shade300 : AppTheme.blueOne,
                        size: 18,
                      ),
                    ],
                  ),
                ),

                // SELECT button
                ElevatedButton(
                  onPressed: () =>
                      context.push('/flight-checkout', extra: itinerary),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.orangeOne,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        tr('flight-result.select').toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward, size: 14),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegRow(
    BuildContext context,
    Flight flight,
    int legIndex,
    int totalLegs,
  ) {
    final firstSeg = flight.flightDTO.first;
    final lastSeg = flight.flightDTO.last;
    final isReturn = totalLegs > 1 && legIndex == totalLegs - 1;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final departColor = isDark ? const Color(0xFF38BDF8) : AppTheme.blueOne;
    final activeColor = isReturn ? AppTheme.orangeOne : departColor;

    return Padding(
      padding: EdgeInsets.only(top: legIndex == 0 ? 0 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // DEPART / RETURN pill badge
          if (totalLegs > 1) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: activeColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: activeColor.withValues(alpha: 0.25)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isReturn ? Icons.flight_land : Icons.flight_takeoff,
                    size: 13,
                    color: activeColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isReturn
                        ? tr('searchBox.return').toUpperCase()
                        : tr('searchBox.depart').toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: activeColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Airline logo + name + duration
          Row(
            children: [
              if (flight.flightAirline.airlineLogo.isNotEmpty)
                Container(
                  width: 36,
                  height: 36,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Image.network(
                    flight.flightAirline.airlineLogo,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.flight, size: 20, color: Colors.grey),
                  ),
                )
              else
                const Icon(Icons.flight, size: 28, color: Colors.grey),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  flight.flightAirline.airlineName,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                _formatDuration(flight.elapsedTime),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Departure -- stop line -- Arrival
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Departure: time + airport code
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatTime(firstSeg.deptTime),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  Text(
                    firstSeg.departureTerminalAirport.airportCode,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),

              // Middle: line with dot first, then "1 Stop" text below
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.grey.shade500
                                  : Colors.grey.shade400,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: 1,
                              color: isDark
                                  ? Colors.grey.shade700
                                  : Colors.grey.shade300,
                            ),
                          ),
                          if (flight.stopsNum > 0)
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: _stopsColor(flight.stopsNum),
                                shape: BoxShape.circle,
                              ),
                            )
                          else
                            Icon(
                              Icons.flight,
                              size: 14,
                              color: isDark
                                  ? Colors.grey.shade500
                                  : Colors.grey.shade400,
                            ),
                          Expanded(
                            child: Container(
                              height: 1,
                              color: isDark
                                  ? Colors.grey.shade700
                                  : Colors.grey.shade300,
                            ),
                          ),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.grey.shade500
                                  : Colors.grey.shade400,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _stopsLabel(flight.stopsNum),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: _stopsColor(flight.stopsNum),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Arrival: time + airport code
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatTime(lastSeg.landTime),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  Text(
                    lastSeg.arrivalTerminalAirport.airportCode,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Thin divider between DEPART and RETURN legs
          if (legIndex < totalLegs - 1)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Divider(
                height: 1,
                thickness: 1,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.grey.shade200,
              ),
            ),
        ],
      ),
    );
  }
}
