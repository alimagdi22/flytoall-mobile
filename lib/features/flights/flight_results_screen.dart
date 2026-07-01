import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/flight_result_state_service.dart';
import '../../../core/theme/app_theme.dart';
import 'widgets/flight_itinerary_card_v2.dart';
import 'widgets/flight_filter_modal.dart';
import '../../../models/flight_result_models.dart';

import 'package:easy_localization/easy_localization.dart';
import 'widgets/flight_skeleton_loader.dart';

/// The Flight Results screen.
/// 
/// Displays flights grouped by the same airline+price (matching Angular's `orgnize()` logic).
/// The sort/filter FAB opens the [FlightFilterModal] bottom sheet.
class FlightResultsScreen extends StatelessWidget {
  const FlightResultsScreen({super.key});

  /// Groups itineraries the same way Angular's `orgnize()` does:
  /// flights with the same first airline code AND the same total price are grouped together.
  List<List<AirItinerary>> _organise(List<AirItinerary> data) {
    final List<List<AirItinerary>> out = [];
    List<AirItinerary> remain = List.from(data);
    int i = 0;
    while (remain.isNotEmpty) {
      if (i > 50) break;
      final first = remain.first;
      final firstAirline = first.allJourney.flights.isNotEmpty &&
              first.allJourney.flights[0].flightDTO.isNotEmpty
          ? first.allJourney.flights[0].flightDTO[0].flightAirline.airlineCode
          : '';
      final firstAmount = first.itinTotalFare.amount;

      final group = remain
          .where((v) {
            final airline = v.allJourney.flights.isNotEmpty &&
                    v.allJourney.flights[0].flightDTO.isNotEmpty
                ? v.allJourney.flights[0].flightDTO[0].flightAirline.airlineCode
                : '';
            return airline == firstAirline && v.itinTotalFare.amount == firstAmount;
          })
          .toList();

      remain = remain
          .where((v) {
            final airline = v.allJourney.flights.isNotEmpty &&
                    v.allJourney.flights[0].flightDTO.isNotEmpty
                ? v.allJourney.flights[0].flightDTO[0].flightAirline.airlineCode
                : '';
            return !(airline == firstAirline && v.itinTotalFare.amount == firstAmount);
          })
          .toList();

      if (group.isNotEmpty) out.add(group);
      i++;
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {

    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.blueOne,
        foregroundColor: Colors.white,
        title: Consumer<FlightResultStateService>(
          builder: (context, state, _) {
            if (state.response?.airItineraries.isNotEmpty == true) {
              final first = state.response!.airItineraries.first;
              final dep = first.allJourney.flights.isNotEmpty &&
                      first.allJourney.flights[0].flightDTO.isNotEmpty
                  ? first.allJourney.flights[0].flightDTO[0].departureTerminalAirport.cityName
                  : '';
              final arr = first.allJourney.flights.isNotEmpty &&
                      first.allJourney.flights[0].flightDTO.isNotEmpty
                  ? first.allJourney.flights[0].flightDTO.last.arrivalTerminalAirport.cityName
                  : '';
              return Text('$dep → $arr', style: const TextStyle(fontSize: 16));
            }
            return Text(tr('flight-result.title'));
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Filter & Sort',
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const FlightFilterModal(),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          Consumer<FlightResultStateService>(
            builder: (context, state, child) {
              // Loading state
              if (state.isLoading) {
                return const FlightSkeletonLoader();
              }

              // Error state
              if (state.error.isNotEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 80, color: AppTheme.orangeOne),
                        const SizedBox(height: 24),
                        Text(
                          tr('flight-result.apiError'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          tr('flight-result.apiErrorSub'),
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 32),
                        ElevatedButton.icon(
                          onPressed: () => context.go('/'),
                          icon: const Icon(Icons.home),
                          label: Text(tr('header.home')),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.blueOne,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final flights = state.filteredItineraries;

              // No results
              if (flights.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.search_off, size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(tr('flight-result.noResults'), style: const TextStyle(fontSize: 16, color: Colors.grey)),
                      const SizedBox(height: 24),
                      TextButton(
                        onPressed: () => state.resetFilters(),
                        child: Text(tr('flight-result.clearFilters')),
                      ),
                    ],
                  ),
                );
              }

              // Organise into groups (same airline + same price) matching Angular
              final groups = _organise(flights);

              return Column(
                children: [
                  // ── Sort chips bar ─────────────────────────────────────────────
                  _buildSortBar(context, state),
                  // ── Results count ─────────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Row(
                      children: [
                        Text(
                          '${flights.length} ${flights.length == 1 ? tr('flight-result.found_single') : tr('flight-result.found')}',
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  // ── Flight list ────────────────────────────────────────────────
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: groups.length,
                      itemBuilder: (context, index) {
                        return FlightItineraryCard(group: groups[index]);
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  /// Horizontal sort chips matching Angular sort buttons (Cheapest, Fastest, Earliest, Latest)
  Widget _buildSortBar(BuildContext context, FlightResultStateService state) {
    final sorts = [
      (SortType.cheapest, tr('flight-result.cheapest')),
      (SortType.shortest, tr('flight-result.fastest')),
      (SortType.departureEarliest, tr('flight-result.earliest')),
      (SortType.departureLatest, tr('flight-result.latest')),
      (SortType.experience, tr('flight-result.best')),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: sorts.map((item) {
          final (type, label) = item;
          final isSelected = state.currentSort == type;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(label),
              selected: isSelected,
              selectedColor: AppTheme.blueOne,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (_) => state.setSortType(type),
            ),
          );
        }).toList(),
      ),
    );
  }
}
