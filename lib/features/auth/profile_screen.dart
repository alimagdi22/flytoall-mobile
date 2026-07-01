import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/auth_state_service.dart';
import '../../models/auth_models.dart';
import 'package:easy_localization/easy_localization.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _profileFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();

  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isChangePasswordMode = false;
  bool _controllersInitialized = false;

  @override
  void initState() {
    super.initState();
    final authService = context.read<AuthStateService>();
    if (authService.user != null) {
      _firstNameController.text = authService.user!.firstName;
      _lastNameController.text = authService.user!.lastName;
      _phoneController.text = authService.user!.phoneNumber ?? '';
      _controllersInitialized = true;
    } else if (authService.isLoggedIn) {
      authService.getUserProfile();
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _updateProfile() async {
    if (_profileFormKey.currentState!.validate()) {
      final authService = context.read<AuthStateService>();
      final updatedUser = User(
        id: authService.user!.id,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: authService.user!.email,
        userName: authService.user!.userName,
        phoneNumber: _phoneController.text.trim(),
      );

      final success = await authService.updateProfile(updatedUser);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('user.profile.profileUpdated'))),
        );
      }
    }
  }

  void _changePassword() async {
    if (_passwordFormKey.currentState!.validate()) {
      final authService = context.read<AuthStateService>();
      final success = await authService.changePassword(
        _oldPasswordController.text,
        _newPasswordController.text,
        _confirmPasswordController.text,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('user.profile.passwordUpdated'))),
        );
        setState(() => _isChangePasswordMode = false);
        _oldPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthStateService>();
    final user = authService.user;

    if (!authService.isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.go('/login');
        }
      });
      return Scaffold(
        appBar: AppBar(title: Text(tr('user.profile.title'))),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(tr('user.profile.title'))),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (!_controllersInitialized) {
      _firstNameController.text = user.firstName;
      _lastNameController.text = user.lastName;
      _phoneController.text = user.phoneNumber ?? '';
      _controllersInitialized = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(tr('user.profile.title')),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (!_isChangePasswordMode) _buildProfileForm(user, authService.isLoading),
            if (_isChangePasswordMode) _buildPasswordForm(authService.isLoading),
            const SizedBox(height: 24),
            if (authService.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(authService.errorMessage!, style: const TextStyle(color: Colors.red)),
              ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _isChangePasswordMode = !_isChangePasswordMode),
                    child: Text(_isChangePasswordMode ? tr('user.profile.backToProfile') : tr('user.profile.changePassword')),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: authService.isLoading 
                      ? null 
                      : (_isChangePasswordMode ? _changePassword : _updateProfile),
                    child: authService.isLoading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(tr('user.profile.save')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileForm(User user, bool isLoading) {
    return Form(
      key: _profileFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildReadOnlyField(tr('user.profile.email'), user.email),
          const SizedBox(height: 16),
          _buildReadOnlyField(tr('user.profile.username'), user.userName),
          const SizedBox(height: 16),
          TextFormField(
            controller: _firstNameController,
            decoration: InputDecoration(labelText: tr('user.profile.firstName')),
            validator: (value) => value == null || value.isEmpty ? tr('checkout.ERRORS.REQUIRED') : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _lastNameController,
            decoration: InputDecoration(labelText: tr('user.profile.lastName')),
            validator: (value) => value == null || value.isEmpty ? tr('checkout.ERRORS.REQUIRED') : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _phoneController,
            decoration: InputDecoration(labelText: tr('user.profile.phoneNumber')),
            keyboardType: TextInputType.phone,
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordForm(bool isLoading) {
    return Form(
      key: _passwordFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _oldPasswordController,
            obscureText: true,
            decoration: InputDecoration(labelText: tr('user.profile.oldPassword')),
            validator: (value) => value == null || value.isEmpty ? tr('checkout.ERRORS.REQUIRED') : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _newPasswordController,
            obscureText: true,
            decoration: InputDecoration(labelText: tr('user.profile.newPassword')),
            validator: (value) => value == null || value.isEmpty ? tr('checkout.ERRORS.REQUIRED') : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: true,
            decoration: InputDecoration(labelText: tr('user.profile.confirmPassword')),
            validator: (value) {
              if (value == null || value.isEmpty) return tr('checkout.ERRORS.REQUIRED');
              if (value != _newPasswordController.text) return tr('user.register.passwordMismatch');
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Text(value, style: const TextStyle(fontSize: 16, color: Colors.black54)),
        ),
      ],
    );
  }
}
