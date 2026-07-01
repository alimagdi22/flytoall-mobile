import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/flight_result_models.dart';
import 'package:provider/provider.dart';
import '../../../core/services/global_state_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'flight_details_modal.dart';
import '../../../core/services/flight_result_state_service.dart';

/// The main card displayed in the Flight Results list.
/// 
/// [group] is a list of itineraries that share the same airline and price
/// (matching Angular's `orgnize()` function). By default only the first is shown.
/// A "More Flights at Same Price" toggle reveals the rest.
class FlightItineraryCard extends StatefulWidget {
  final List<AirItinerary> group;

  const FlightItineraryCard({super.key, required this.group});

  @override
  State<FlightItineraryCard> createState() => _FlightItineraryCardState();
}

class _FlightItineraryCardState extends State<FlightItineraryCard> {
  /// Whether the "More flights at same price" group is expanded
  bool _showMore = false;

  @override
  Widget build(BuildContext context) {
    final visibleItems = _showMore ? widget.group : [widget.group.first];
    return Column(
      children: [
        ...visibleItems.asMap().entries.map((entry) {
          final i = entry.key;
          final itinerary = entry.value;
          return _ItineraryItem(
            itinerary: itinerary,
            // Only the very first card in the group shows the "More Flights" toggle
            showMoreToggle: i == 0 && widget.group.length > 1,
            onMoreToggle: () => setState(() => _showMore = !_showMore),
            isMoreExpanded: _showMore,
            moreCount: widget.group.length - 1,
          );
        }),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

/// A single itinerary item inside the card group.
/// Handles its own "show flight details" expanded state.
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
    return '${h}${tr('flight-result.h')} ${m}${tr('flight-result.m')}';
  }

  String _formatTime(String time) {
    // time is like "14:30:00" or "14:30"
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

    return GestureDetector(
      onTap: () => _showFlightDetails(context),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── All flight legs ────────────────────────────────────────
                  // OneWay → 1 leg, RoundTrip → 2 legs, MultiCity → N legs
                  ...flights.asMap().entries.map((entry) {
                    final legIndex = entry.key;
                    final flight = entry.value;
                    return _buildLegRow(context, flight, legIndex, flights.length);
                  }),

                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),

                  // ── Price + Book row ───────────────────────────────────────
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Baggage
                            if (itinerary.baggageInformation.isNotEmpty)
                              Row(
                                children: [
                                  Icon(
                                    itinerary.baggageInformation[0].baggage.contains('0')
                                        ? Icons.luggage_outlined
                                        : Icons.luggage,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    itinerary.baggageInformation[0].baggage,
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            const SizedBox(height: 4),
                            // Refundable status
                            Text(
                              itinerary.isRefundable ? tr('flight-result.refundable') : tr('flight-result.nonRefundable'),
                              style: TextStyle(
                                fontSize: 12,
                                color: itinerary.isRefundable ? Colors.green : Colors.red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            globalState.formatPrice(itinerary.itinTotalFare.amount.toDouble(), currencyCode: itinerary.itinTotalFare.currencyCode),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                              color: AppTheme.blueOne,
                            ),
                          ),
                          const SizedBox(height: 6),
                          // ── Book / Select button ───────────────────────────
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () {
                              // Navigate to flight checkout, passing itinerary via GoRouter extra
                              context.push('/flight-checkout', extra: itinerary);
                            },
                            child: Text(tr('flight-result.select'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Card Footer ──────────────────────�                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.info_outline, size: 16, color: AppTheme.blueOne),
                              const SizedBox(width: 4),
                              Text(tr('flight-result.flightDetails'),
                                  style: const TextStyle(color: AppTheme.blueOne, fontWeight: FontWeight.w600)),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.keyboard_arrow_right,
                                size: 18, color: AppTheme.blueOne,
                              ),
                            ],
                          ),
                          // "More flights at same price" toggle
                          if (widget.showMoreToggle)
                            GestureDetector(
                              onTap: widget.onMoreToggle,
                              child: Text(
                                widget.isMoreExpanded
                                    ? tr('flight-result.showLess')
                                    : '+${widget.moreCount} ${tr('flight-result.moreFlightsAtSamePrice')}',
                                style: const TextStyle(
                                  color: AppTheme.orangeOne,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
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
          ],
        ),
      ),
    );
  }
}le: const TextStyle(
                                  color: AppTheme.orangeOne,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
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
          ],
        ),
      ),
    );
  }

  /// Builds one leg row showing airline, dep → arr, stops, duration.
  Widget _buildLegRow(BuildContext context, Flight flight, int legIndex, int totalLegs) {
    final firstSeg = flight.flightDTO.first;
    final lastSeg = flight.flightDTO.last;
    final isReturn = totalLegs > 1 && legIndex == totalLegs - 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (totalLegs > 1) ...[
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isReturn ? AppTheme.orangeOne.withOpacity(0.15) : AppTheme.blueOne.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  isReturn ? '↩ ${tr('searchBox.return')}' : '↗ ${tr('searchBox.depart')}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isReturn ? AppTheme.orangeOne : AppTheme.blueOne,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            // Airline logo + name
            if (flight.flightAirline.airlineLogo.isNotEmpty)
              Image.network(
                flight.flightAirline.airlineLogo,
                width: 28, height: 28,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.flight, size: 28, color: Colors.grey),
              )
            else
              const Icon(Icons.flight, size: 28, color: Colors.grey),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                flight.flightAirline.airlineName,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Duration
            Text(
              _formatDuration(flight.elapsedTime),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            // Departure
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatTime(firstSeg.deptTime),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Text(
                  '${firstSeg.departureTerminalAirport.cityName} (${firstSeg.departureTerminalAirport.airportCode})',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
            // Stop line
            Expanded(
              child: Column(
                children: [
                  Text(
                    _stopsLabel(flight.stopsNum),
                    style: TextStyle(fontSize: 11, color: _stopsColor(flight.stopsNum), fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  Row(
                    children: [
                      Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.grey, shape: BoxShape.circle)),
                      Expanded(child: Container(height: 1, color: Colors.grey.shade300)),
                      Icon(Icons.flight, size: 16, color: Colors.grey.shade400),
                      Expanded(child: Container(height: 1, color: Colors.grey.shade300)),
                      Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.grey, shape: BoxShape.circle)),
                    ],
                  ),
                ],
              ),
            ),
            // Arrival
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatTime(lastSeg.landTime),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Text(
                  '${lastSeg.arrivalTerminalAirport.cityName} (${lastSeg.arrivalTerminalAirport.airportCode})',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
        if (legIndex < totalLegs - 1)
          const Padding(padding: EdgeInsets.only(top: 12), child: Divider()),
      ],
    );
  }
}
