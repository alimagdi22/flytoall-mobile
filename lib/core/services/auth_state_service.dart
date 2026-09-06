import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/auth_models.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';

class AuthStateService extends ChangeNotifier {
  final AuthRepository _authRepository;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  User? _user;
  User? get user => _user;

  String? _token;
  bool get isLoggedIn => _token != null;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  AuthStateService(this._authRepository) {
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

    final result = await _authRepository.login(email, password);
    return result.fold(
      onSuccess: (token) async {
        _token = token;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', _token!);
        await prefs.setString('user_email', email);
        await getUserProfile();
        _setLoading(false);
        return true;
      },
      onFailure: (error) {
        _errorMessage = error;
        _setLoading(false);
        return false;
      },
    );
  }

  Future<bool> register(RegisterRequest request) async {
    _setLoading(true);
    _errorMessage = null;

    final result = await _authRepository.register(request);
    _setLoading(false);
    return result.fold(
      onSuccess: (_) => true,
      onFailure: (error) {
        _errorMessage = error;
        return false;
      },
    );
  }

  Future<bool> verifyOtp(String otp, String email) async {
    _setLoading(true);
    _errorMessage = null;

    final result = await _authRepository.verifyOtp(otp, email);
    return result.fold(
      onSuccess: (token) async {
        if (token != null) {
          _token = token;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('jwt_token', _token!);
          await prefs.setString('user_email', email);
          await getUserProfile();
        }
        _setLoading(false);
        return true;
      },
      onFailure: (error) {
        _errorMessage = error;
        _setLoading(false);
        return false;
      },
    );
  }

  Future<bool> resendOtp(String email) async {
    final result = await _authRepository.resendOtp(email);
    return result.dataOrNull ?? false;
  }

  Future<bool> forgotPassword(String email) async {
    _setLoading(true);
    _errorMessage = null;

    final result = await _authRepository.forgotPassword(email);
    _setLoading(false);
    return result.fold(
      onSuccess: (_) => true,
      onFailure: (error) {
        _errorMessage = error;
        return false;
      },
    );
  }

  Future<void> getUserProfile() async {
    if (_token == null) return;
    final result = await _authRepository.getUserProfile(_token!);
    result.fold(
      onSuccess: (entity) async {
        _user = User(
          id: entity.id,
          firstName: entity.firstName,
          lastName: entity.lastName,
          email: entity.email,
          userName: entity.userName,
          phoneNumber: entity.phoneNumber,
        );
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_email', _user!.email);
        notifyListeners();
      },
      onFailure: (error) async {
        if (error.contains('Invalid token') ||
            error.contains('Unauthorized') ||
            error.contains('token expired')) {
          await logout();
        }
      },
    );
  }

  Future<bool> updateProfile(User updatedUser) async {
    if (_token == null) return false;
    _setLoading(true);
    final entity = UserEntity(
      id: updatedUser.id,
      firstName: updatedUser.firstName,
      lastName: updatedUser.lastName,
      email: updatedUser.email,
      userName: updatedUser.userName,
      phoneNumber: updatedUser.phoneNumber,
    );
    final result = await _authRepository.updateProfile(_token!, entity);
    _setLoading(false);
    return result.fold(
      onSuccess: (updatedEntity) {
        _user = User(
          id: updatedEntity.id,
          firstName: updatedEntity.firstName,
          lastName: updatedEntity.lastName,
          email: updatedEntity.email,
          userName: updatedEntity.userName,
          phoneNumber: updatedEntity.phoneNumber,
        );
        notifyListeners();
        return true;
      },
      onFailure: (error) {
        _errorMessage = error;
        return false;
      },
    );
  }

  Future<bool> changePassword(String oldPassword, String newPassword, String confirmPassword) async {
    if (_token == null) return false;
    _setLoading(true);
    final result = await _authRepository.changePassword(_token!, oldPassword, newPassword, confirmPassword);
    _setLoading(false);
    return result.fold(
      onSuccess: (_) => true,
      onFailure: (error) {
        _errorMessage = error;
        return false;
      },
    );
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
