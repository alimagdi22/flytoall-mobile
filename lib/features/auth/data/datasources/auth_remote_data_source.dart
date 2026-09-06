import 'package:dio/dio.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/api/environment.dart';
import '../../../../core/common/api_response.dart';
import '../../../../models/auth_models.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponse> login(LoginRequest request);
  Future<ApiResponse<dynamic>> register(RegisterRequest request);
  Future<ApiResponse<dynamic>> forgetPassword(String email);
  Future<ApiResponse<dynamic>> verifyOtp(String otp, String email);
  Future<ApiResponse<dynamic>> resendOtp(String email);
  Future<User> getUserProfile(String token);
  Future<ApiResponse<dynamic>> editUserProfile(String token, User user);
  Future<ApiResponse<dynamic>> changePassword(String token, Map<String, dynamic> body);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient _apiClient;
  final String _baseUrl = '${Environment.users}/api/user';

  AuthRemoteDataSourceImpl(this._apiClient);

  @override
  Future<LoginResponse> login(LoginRequest request) async {
    final response = await _apiClient.dio.post(
      '$_baseUrl/Login',
      data: request.toJson(),
    );
    return LoginResponse.fromJson(response.data);
  }

  @override
  Future<ApiResponse<dynamic>> register(RegisterRequest request) async {
    final response = await _apiClient.dio.post(
      '$_baseUrl/register',
      data: request.toJson(),
    );
    return ApiResponse.fromJson(response.data, (json) => json);
  }

  @override
  Future<ApiResponse<dynamic>> forgetPassword(String email) async {
    final response = await _apiClient.dio.post(
      '$_baseUrl/customerForgotPassword',
      data: {'email': email},
    );
    return ApiResponse.fromJson(response.data, (json) => json);
  }

  @override
  Future<ApiResponse<dynamic>> verifyOtp(String otp, String email) async {
    final response = await _apiClient.dio.post(
      '$_baseUrl/verifyOtp',
      data: {'otp': otp, 'email': email},
    );
    return ApiResponse.fromJson(response.data, (json) => json);
  }

  @override
  Future<ApiResponse<dynamic>> resendOtp(String email) async {
    final response = await _apiClient.dio.get(
      '$_baseUrl/ResendOTP',
      options: Options(headers: {'userEmail': email}),
    );
    return ApiResponse.fromJson(response.data, (json) => json);
  }

  @override
  Future<User> getUserProfile(String token) async {
    final response = await _apiClient.dio.get(
      '$_baseUrl/getUser',
      options: Options(headers: {'token': token}),
    );
    if (response.statusCode == 200 && response.data['status'] == 0) {
      return User.fromJson(response.data['returnObject']);
    } else {
      throw Exception(response.data['message'] ?? 'Failed to get profile');
    }
  }

  @override
  Future<ApiResponse<dynamic>> editUserProfile(String token, User user) async {
    final response = await _apiClient.dio.post(
      '$_baseUrl/editUser',
      data: user.toJson(),
      options: Options(headers: {'token': token}),
    );
    return ApiResponse.fromJson(response.data, (json) => json);
  }

  @override
  Future<ApiResponse<dynamic>> changePassword(String token, Map<String, dynamic> body) async {
    final response = await _apiClient.dio.post(
      '$_baseUrl/changePassword',
      data: body,
      options: Options(headers: {'token': token}),
    );
    return ApiResponse.fromJson(response.data, (json) => json);
  }
}
