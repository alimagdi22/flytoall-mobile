import 'package:dio/dio.dart';
import '../../models/auth_models.dart';
import 'api_client.dart';

class AuthApiService {
  final ApiClient _apiClient;
  
  // Note: users api base url could be different from flight search.
  // We'll configure this later, using placeholder url for now.
  final String _baseUrl = 'https://Usersapi.flytoall.com/api/user';

  AuthApiService(this._apiClient);

  Future<LoginResponse> login(LoginRequest request) async {
    try {
      final response = await _apiClient.dio.post(
        '$_baseUrl/Login',
        data: request.toJson(),
      );
      return LoginResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> register(RegisterRequest request) async {
    try {
      final response = await _apiClient.dio.post(
        '$_baseUrl/register',
        data: request.toJson(),
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> forgetPassword(String email) async {
    try {
      final response = await _apiClient.dio.post(
        '$_baseUrl/customerForgotPassword',
        data: {'email': email},
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> verifyOtp(String otp, String email) async {
    try {
      final response = await _apiClient.dio.post(
        '$_baseUrl/verifyOtp',
        data: {'otp': otp, 'email': email},
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> resendOtp(String email) async {
    try {
      final response = await _apiClient.dio.get(
        '$_baseUrl/ResendOTP',
        options: Options(headers: {'userEmail': email}),
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<User> getUserProfile(String token) async {
    try {
      final response = await _apiClient.dio.get(
        '$_baseUrl/getUser',
        options: Options(headers: {'token': token}),
      );
      if (response.statusCode == 200 && response.data['status'] == 0) {
        return User.fromJson(response.data['returnObject']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to get profile');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> editUserProfile(String token, User user) async {
    try {
      final response = await _apiClient.dio.post(
        '$_baseUrl/editUser',
        data: user.toJson(),
        options: Options(headers: {'token': token}),
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> changePassword(String token, Map<String, dynamic> body) async {
    try {
      final response = await _apiClient.dio.post(
        '$_baseUrl/changePassword',
        data: body,
        options: Options(headers: {'token': token}),
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}
