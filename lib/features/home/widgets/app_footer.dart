import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.blueOne,
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset('assets/images/logo.png', width: 150),
          const SizedBox(height: 16),
          Text(
            tr('footer.description'),
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 32),
          
          _buildLink(context, tr('footer.home'), '/'),
          _buildLink(context, tr('footer.aboutUs'), '/about'),
          _buildLink(context, tr('footer.contactUs'), '/contact'),
          _buildLink(context, tr('footer.privacyPolicy'), '/privacy'),
          _buildLink(context, tr('footer.terms'), '/terms'),
          
          const SizedBox(height: 32),
          const Divider(color: Colors.white24),
          const SizedBox(height: 24),
          
          _buildContactItem(
            icon: Icons.email_outlined,
            label: tr('footer.email'),
            value: 'reservations@Maalem-Tours.com',
            onTap: () => _launchURL('mailto:reservations@Maalem-Tours.com'),
          ),
          _buildContactItem(
            icon: Icons.phone_outlined,
            label: '+20 121 111 0310',
            value: '( Support )',
            onTap: () => _launchURL('tel:+201211110310'),
          ),
          _buildContactItem(
            icon: Icons.location_on_outlined,
            label: 'Cairo Office',
            value: '114 Tahrir Street, Cairo State of Egypt.',
            onTap: () => _launchURL('https://g.co/kgs/A7fLMkV'),
          ),
          
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSocialIcon('facebook.svg', 'https://facebook.com'),
              _buildSocialIcon('instagram.svg', 'https://instagram.com'),
              _buildSocialIcon('linkedin.svg', 'https://linkedin.com'),
            ],
          ),
          
          const SizedBox(height: 24),
          Center(
            child: Text(
              '${tr('footer.rights')} © 2026 flytoall',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildLink(BuildContext context, String title, String path) {
    return InkWell(
      onTap: () => context.push(path),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          title,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildContactItem({required IconData icon, required String label, required String value, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.orangeOne, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(value, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialIcon(String iconName, String url) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: InkWell(
        onTap: () => _launchURL(url),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: SvgPicture.asset(
            'assets/icons/$iconName',
            width: 20,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
        ),
      ),
    );
  }
}
