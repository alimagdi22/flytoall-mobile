import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../models/flight_result_models.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../flight_details_modal.dart';


class FlightSummaryCard extends StatelessWidget {
  final AirItinerary itinerary;

  const FlightSummaryCard({super.key, required this.itinerary});

  void _showFlightDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FlightDetailsModal(itinerary: itinerary),
    );
  }
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: () => _showFlightDetails(context),
      child: Card(
        elevation: 0,
        color: colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.onSurface.withValues(alpha: 0.1)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.flight_takeoff, color: colorScheme.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    tr('searchBox.${itinerary.flightType.toLowerCase()}'),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                      fontSize: 14.sp,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: itinerary.isRefundable
                          ? Colors.green.withValues(alpha: 0.1)
                          : Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      itinerary.isRefundable ? tr('flight-result.refundable') : tr('flight-result.nonRefundable'),
                      style: TextStyle(
                        color: itinerary.isRefundable ? Colors.green : Colors.red,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              ...itinerary.allJourney.flights.map((flight) {
                final firstLeg = flight.flightDTO.first;
                final lastLeg = flight.flightDTO.last;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Image.network(
                          flight.flightAirline.airlineLogo,
                          width: 32,
                          height: 32,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.airplanemode_active),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${firstLeg.departureTerminalAirport.cityCode} → ${lastLeg.arrivalTerminalAirport.cityCode}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16.sp,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              '${_formatDate(context, firstLeg.departureDate)} • ${flight.flightAirline.airlineName}',
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _formatTime(firstLeg.deptTime),
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
                          ),
                          Text(
                            flight.stopsNum == 0 
                                ? tr('flight-result.direct') 
                                : '${flight.stopsNum} ${flight.stopsNum == 1 ? tr('flight-result.stop') : tr('flight-result.stops')}',
                            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12.sp),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(BuildContext context, String date) {
    try {
      final dt = DateTime.parse(date);
      return DateFormat('dd MMM yyyy', context.locale.languageCode).format(dt);
    } catch (e) {
      return date;
    }
  }

  String _formatTime(String time) {
    try {
      final parts = time.split(':');
      if (parts.length >= 2) return '${parts[0]}:${parts[1]}';
      return time;
    } catch (e) {
      return time;
    }
  }
}
