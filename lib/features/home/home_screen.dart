import 'package:flutter/material.dart';

import '../../shared/widgets/global_header_actions.dart';
import '../../core/theme/app_theme.dart';
import 'widgets/flight_search_form.dart';
import 'widgets/popular_destinations.dart';
import 'widgets/most_searched_flights.dart';
import 'widgets/why_us.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(actions: const [GlobalHeaderActions()]),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                // Header Image/Banner (Simulated)
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: const BoxDecoration(color: AppTheme.blueOne),
                  child: Center(
                    child: Image.asset('assets/images/logo.png', width: 200),
                  ),
                ),

                // Flight Search Form overlaps the banner slightly
                Transform.translate(
                  offset: const Offset(0, -30),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: FlightSearchForm(),
                  ),
                ),

                // Real Sections
                const PopularDestinations(),
                const SizedBox(height: 16),
                const MostSearchedFlights(),
                const SizedBox(height: 16),
                const WhyUs(),
                const SizedBox(height: 16),
                // const MobileAppAd(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
