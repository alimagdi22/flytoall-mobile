import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';

class WhyUs extends StatelessWidget {
  const WhyUs({super.key});

  @override
  Widget build(BuildContext context) {
    final reasons = [
      {'icon': Icons.verified_user_outlined, 'title': tr('home.whyUsTitle1'), 'desc': tr('home.whyUsDesc1')},
      {'icon': Icons.support_agent_outlined, 'title': tr('home.whyUsTitle2'), 'desc': tr('home.whyUsDesc2')},
      {'icon': Icons.price_check_outlined, 'title': tr('home.whyUsTitle3'), 'desc': tr('home.whyUsDesc3')},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('home.whyChooseUs'),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.blueOne),
          ),
          const SizedBox(height: 16),
          ...reasons.map((r) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.orangeOne.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(r['icon'] as IconData, color: AppTheme.orangeOne),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(r['desc'] as String, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}
