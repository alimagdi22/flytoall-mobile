import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/auth_models.dart';
import '../api/auth_api_service.dart';
import '../utils/encryption_utils.dart';

class AuthStateService extends ChangeNotifier {
  final AuthApiService _apiService;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  User? _user;
  User? get user => _user;

  String? _token;
  bool get isLoggedIn => _token != null;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  AuthStateService(this._apiService) {
    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('jwt_token');
    if (_token != null) {
      await getUserProfile();
    }
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final encryptedPassword = EncryptionUtils.encryptPassword(password);
      final request = LoginRequest(email: email, password: encryptedPassword);
      final response = await _apiService.login(request);

      if (response.status == 0 && response.token != null) {
        _token = response.token;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', _token!);
        await prefs.setString('user_email', email);
        await getUserProfile();
        _setLoading(false);
        return true;
      } else {
        _errorMessage = response.message ?? 'Login failed';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'An error occurred during login. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register(RegisterRequest request) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final encryptedRequest = RegisterRequest(
        firstName: request.firstName,
        lastName: request.lastName,
        username: request.username,
        email: request.email,
        password: EncryptionUtils.encryptPassword(request.password),
        confirmPassword: EncryptionUtils.encryptPassword(request.confirmPassword),
        phoneNumber: request.phoneNumber,
        isTemporary: request.isTemporary,
        isOAuthEnabled: request.isOAuthEnabled,
      );
      final response = await _apiService.register(encryptedRequest);
      _setLoading(false);
      if (response['status'] == 0) {
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Registration failed';
        return false;
      }
    } catch (e) {
      _errorMessage = 'An error occurred during registration.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> verifyOtp(String otp, String email) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final response = await _apiService.verifyOtp(otp, email);
      if (response['status'] == 0) {
        final token = response['returnObject']?['token'];
        if (token != null) {
          _token = token;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('jwt_token', _token!);
          await prefs.setString('user_email', email);
          await getUserProfile();
        }
        _setLoading(false);
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Verification failed';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Verification failed. Please check the OTP.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> resendOtp(String email) async {
    try {
      final response = await _apiService.resendOtp(email);
      return response['status'] == 0;
    } catch (e) {
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final response = await _apiService.forgetPassword(email);
      _setLoading(false);
      if (response['status'] == 0) {
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Failed to send reset link';
        return false;
      }
    } catch (e) {
      _errorMessage = 'An error occurred. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  Future<void> getUserProfile() async {
    if (_token == null) return;
    try {
      _user = await _apiService.getUserProfile(_token!);
      if (_user != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_email', _user!.email);
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error getting profile: $e');
      final errorMsg = e.toString();
      if (errorMsg.contains('Invalid token') ||
          errorMsg.contains('Unauthorized') ||
          errorMsg.contains('token expired')) {
        await logout();
      }
    }
  }

  Future<bool> updateProfile(User updatedUser) async {
    if (_token == null) return false;
    _setLoading(true);
    try {
      final response = await _apiService.editUserProfile(_token!, updatedUser);
      if (response['status'] == 0) {
        if (response['returnObject'] != null) {
          _user = User.fromJson(response['returnObject']);
        } else {
          _user = updatedUser;
        }
        _setLoading(false);
        return true;
      }
      _errorMessage = response['message'];
    } catch (e) {
      _errorMessage = 'Failed to update profile';
    }
    _setLoading(false);
    return false;
  }

  Future<bool> changePassword(String oldPassword, String newPassword, String confirmPassword) async {
    if (_token == null) return false;
    _setLoading(true);
    try {
      final body = {
        'oldPassword': EncryptionUtils.encryptPassword(oldPassword),
        'newPassword': EncryptionUtils.encryptPassword(newPassword),
        'confirmPassword': EncryptionUtils.encryptPassword(confirmPassword),
      };
      final response = await _apiService.changePassword(_token!, body);
      _setLoading(false);
      if (response['status'] == 0) {
        return true;
      }
      _errorMessage = response['message'];
    } catch (e) {
      _errorMessage = 'Failed to change password';
    }
    _setLoading(false);
    return false;
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('user_email');
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
