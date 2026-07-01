import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/cms_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';

class StaticPage extends StatefulWidget {
  final String titleKey;
  final String slug;

  const StaticPage({super.key, required this.titleKey, required this.slug});

  @override
  State<StaticPage> createState() => _StaticPageState();
}

class _StaticPageState extends State<StaticPage> {
  final _cmsService = CmsService();
  String? _htmlContent;
  bool _isLoading = true;

  // Contact Form controllers
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadContent();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadContent() async {
    try {
      final data = await _cmsService.getPageContent(widget.slug);
      if (mounted) {
        setState(() {
          if (data != null && data['content'] != null) {
            final isArabic = context.locale.languageCode == 'ar';
            _htmlContent = isArabic 
                ? (data['contentArabic'] ?? data['content']) 
                : data['content'];
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _launchUrlHelper(String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      // Ignore URL launch errors
    }
  }

  void _submitContactForm() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
      });

      // Simulate a network call for form submission
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });

          // Show high-fidelity success modal
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Column(
                children: [
                  Icon(Icons.check_circle, color: AppTheme.greenOne, size: 64),
                  SizedBox(height: 16),
                  Text('Thank You!', style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              content: Text(
                tr('contactUs.sucess'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              actions: [
                Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.blueOne,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      _nameController.clear();
                      _emailController.clear();
                      _subjectController.clear();
                      _messageController.clear();
                    },
                    child: Text(tr('searchBox.done')),
                  ),
                ),
              ],
            ),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final hasContent = _htmlContent != null && _htmlContent!.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(tr(widget.titleKey)),
        backgroundColor: AppTheme.blueOne,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.blueOne))
          : hasContent
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr(widget.titleKey),
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.blueOne),
                      ),
                      const SizedBox(height: 16),
                      HtmlWidget(
                        _htmlContent!,
                        textStyle: const TextStyle(fontSize: 16, height: 1.6),
                      ),
                    ],
                  ),
                )
              : _buildLocalPage(widget.slug, isArabic),
    );
  }

  // Local fallback builders if CMS returns empty/null
  Widget _buildLocalPage(String slug, bool isArabic) {
    switch (slug) {
      case 'about-us':
        return _buildLocalAboutUs(isArabic);
      case 'privacy-policy':
        return _buildLocalPrivacyPolicy();
      case 'terms':
        return _buildLocalTerms();
      case 'contact':
        return _buildLocalContact(isArabic);
      default:
        return const Center(child: Text('Page not found.'));
    }
  }

  // Beautiful local fallback for "About Us"
  Widget _buildLocalAboutUs(bool isArabic) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner Image with Gradient overlay
          Stack(
            children: [
              Container(
                height: 200,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/airplane_bg2.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.blueOne.withValues(alpha: 0.8),
                      Colors.transparent,
                    ],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),
              Positioned(
                bottom: 24,
                left: isArabic ? null : 24,
                right: isArabic ? 24 : null,
                child: Text(
                  tr('aboutUs.About Us'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Story Section
                Text(
                  tr('aboutUs.About flytoall'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.blueOne,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tr('aboutUs.Simplicity'),
                  style: TextStyle(
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  tr('aboutUs.flytoall'),
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 24),

                // Mission & Vision Grid
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildMissionVisionCard(
                        title: tr('aboutUs.missionTitle'),
                        description: tr('aboutUs.missionDescription'),
                        icon: Icons.rocket_launch_outlined,
                        gradientColor: AppTheme.orangeOne,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildMissionVisionCard(
                        title: tr('aboutUs.visionTitle'),
                        description: tr('aboutUs.visionDescription'),
                        icon: Icons.visibility_outlined,
                        gradientColor: AppTheme.blueThree,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 24),

                // Stats Section (Why Fly With Us)
                Text(
                  tr('aboutUs.Why flytoall'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.blueOne,
                  ),
                ),
                const SizedBox(height: 16),
                _buildStatItem(
                  icon: Icons.flight_takeoff,
                  text: tr('aboutUs.worldwide'),
                  color: AppTheme.blueThree,
                ),
                _buildStatItem(
                  icon: Icons.verified_user_outlined,
                  text: tr('aboutUs.trusted'),
                  color: AppTheme.greenOne,
                ),
                _buildStatItem(
                  icon: Icons.work_history_outlined,
                  text: tr('aboutUs.experience'),
                  color: AppTheme.orangeOne,
                ),
                _buildStatItem(
                  icon: Icons.sentiment_satisfied_alt,
                  text: tr('aboutUs.happy'),
                  color: Colors.amber,
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionVisionCard({
    required String title,
    required String description,
    required IconData icon,
    required Color gradientColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: gradientColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: gradientColor, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.blueOne,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Local fallback for "Privacy Policy" using easy_localization HTML
  Widget _buildLocalPrivacyPolicy() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('privacy-policy.title'),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.blueOne,
            ),
          ),
          const SizedBox(height: 16),
          HtmlWidget(
            tr('privacy-policy.content'),
            textStyle: const TextStyle(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // Local fallback for "Terms" using easy_localization HTML
  Widget _buildLocalTerms() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('terms.title'),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.blueOne,
            ),
          ),
          const SizedBox(height: 16),
          HtmlWidget(
            tr('terms.content'),
            textStyle: const TextStyle(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // Local fallback for "Contact Us" featuring gorgeous form & local info
  Widget _buildLocalContact(bool isArabic) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner or Intro
          Text(
            tr('contactUs.contactUs'),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.blueOne,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tr('contactUs.sendMsg'),
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 24),

          // Interactive Contact Info Cards
          _buildContactInfoCard(
            icon: Icons.phone_outlined,
            title: tr('contactUs.phone'),
            subtitle: '+20 121 111 0310',
            onTap: () => _launchUrlHelper('tel:+201211110310'),
          ),
          const SizedBox(height: 12),
          _buildContactInfoCard(
            icon: Icons.chat_bubble_outline,
            title: tr('contactUs.whatsApp'),
            subtitle: '+965 90956788',
            onTap: () => _launchUrlHelper('https://wa.me/96590956788'),
          ),
          const SizedBox(height: 12),
          _buildContactInfoCard(
            icon: Icons.email_outlined,
            title: tr('contactUs.email'),
            subtitle: 'reservations@Maalem-Tours.com',
            onTap: () => _launchUrlHelper('mailto:reservations@Maalem-Tours.com'),
          ),
          const SizedBox(height: 12),
          _buildContactInfoCard(
            icon: Icons.location_on_outlined,
            title: tr('footer.address'),
            subtitle: tr('contactUs.address'),
            onTap: () => _launchUrlHelper('https://maps.google.com/?q=Sharq+Kuwait+City'),
          ),
          const SizedBox(height: 32),

          // Message Form Header
          Text(
            tr('contactUs.send'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.blueOne,
            ),
          ),
          const SizedBox(height: 16),

          // Form
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Name Field
                TextFormField(
                  controller: _nameController,
                  enabled: !_isSubmitting,
                  decoration: InputDecoration(
                    labelText: tr('contactUs.name'),
                    hintText: 'John Doe',
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return tr('contactUs.nameValidation');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Email Field
                TextFormField(
                  controller: _emailController,
                  enabled: !_isSubmitting,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: tr('contactUs.email'),
                    hintText: 'email@example.com',
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return tr('contactUs.EmailValidation');
                    }
                    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                    if (!emailRegex.hasMatch(value)) {
                      return tr('contactUs.EmailValidation');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Subject Field
                TextFormField(
                  controller: _subjectController,
                  enabled: !_isSubmitting,
                  decoration: InputDecoration(
                    labelText: tr('contactUs.subject'),
                    prefixIcon: const Icon(Icons.subject_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return tr('contactUs.subjectValidation');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Message Field
                TextFormField(
                  controller: _messageController,
                  enabled: !_isSubmitting,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: tr('contactUs.msg'),
                    alignLabelWithHint: true,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 56),
                      child: Icon(Icons.message_outlined),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return tr('contactUs.messageValidation');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Submit Button
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitContactForm,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Text(tr('contactUs.submit')),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.blueOne.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppTheme.blueOne, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
        ),
        trailing: const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
      ),
    );
  }
}
