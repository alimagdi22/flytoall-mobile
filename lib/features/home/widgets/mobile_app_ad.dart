import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MobileAppAd extends StatelessWidget {
  const MobileAppAd({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.blueOne,
        borderRadius: BorderRadius.circular(24),
        image: const DecorationImage(
          image: AssetImage('assets/images/airplane_bg2.jpg'), // I'll copy this too
          fit: BoxFit.cover,
          opacity: 0.1,
        ),
      ),
      child: Column(
        children: [
          Text(
            tr('home.promoTitle'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            tr('home.promoContent'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildStoreButton('apple-store-button.svg'),
              const SizedBox(width: 12),
              _buildStoreButton('google-store-button.svg'),
            ],
          ),
          const SizedBox(height: 24),
          Image.asset('assets/images/app.png', height: 250),
        ],
      ),
    );
  }

  Widget _buildStoreButton(String icon) {
    return InkWell(
      onTap: () {},
      child: SvgPicture.asset('assets/icons/$icon', height: 40),
    );
  }
}
