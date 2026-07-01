import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class CheckoutSkeletonLoader extends StatelessWidget {
  const CheckoutSkeletonLoader({super.key});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? Colors.grey.shade800 : Colors.grey.shade300;
    final highlightColor = isDark ? Colors.grey.shade700 : Colors.grey.shade100;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Shimmer.fromColors(
        baseColor: baseColor,
        highlightColor: highlightColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stepper
            Row(
              children: [
                _buildCircle(),
                Expanded(child: Container(height: 2, color: Colors.white, margin: const EdgeInsets.symmetric(horizontal: 8))),
                _buildCircle(),
              ],
            ),
            const SizedBox(height: 24),
            // Flight Summary Card
            _buildCardSkeleton(context, height: 120),
            const SizedBox(height: 16),
            // Contact Information Card
            _buildCardSkeleton(context, height: 200),
            const SizedBox(height: 16),
            // Branded Fares / Additional section
            _buildCardSkeleton(context, height: 150),
          ],
        ),
      ),
    );
  }

  Widget _buildCircle() {
    return Column(
      children: [
        Container(width: 30, height: 30, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
        const SizedBox(height: 4),
        Container(width: 50, height: 10, color: Colors.white),
      ],
    );
  }

  Widget _buildCardSkeleton(BuildContext context, {required double height}) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
