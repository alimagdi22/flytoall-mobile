import '../../../../core/common/result.dart';
import '../../../../core/utils/encryption_utils.dart';
import '../../../../models/auth_models.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl(this._remoteDataSource);

  @override
  Future<Result<String, String>> login(String email, String password) async {
    try {
      final encryptedPassword = EncryptionUtils.encryptPassword(password);
      final request = LoginRequest(email: email, password: encryptedPassword);
      final response = await _remoteDataSource.login(request);

      if (response.status == 0 && response.token != null) {
        return Success(response.token!);
      } else {
        return Failure(response.message ?? 'Login failed');
      }
    } catch (e) {
      return Failure('An error occurred during login. Please try again.');
    }
  }

  @override
  Future<Result<bool, String>> register(RegisterRequest request) async {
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
      final response = await _remoteDataSource.register(encryptedRequest);
      if (response.isSuccess) {
        return const Success(true);
      } else {
        return Failure(response.message ?? 'Registration failed');
      }
    } catch (e) {
      return const Failure('An error occurred during registration.');
    }
  }

  @override
  Future<Result<UserEntity, String>> getUserProfile(String token) async {
    try {
      final userModel = await _remoteDataSource.getUserProfile(token);
      return Success(_mapUserToEntity(userModel));
    } catch (e) {
      return Failure(e.toString());
    }
  }

  @override
  Future<Result<bool, String>> forgotPassword(String email) async {
    try {
      final response = await _remoteDataSource.forgetPassword(email);
      if (response.isSuccess) {
        return const Success(true);
      } else {
        return Failure(response.message ?? 'Failed to send reset link');
      }
    } catch (e) {
      return const Failure('An error occurred. Please try again.');
    }
  }

  @override
  Future<Result<String?, String>> verifyOtp(String otp, String email) async {
    try {
      final response = await _remoteDataSource.verifyOtp(otp, email);
      if (response.isSuccess) {
        final token = response.data?['token'] as String?;
        return Success(token);
      } else {
        return Failure(response.message ?? 'Verification failed');
      }
    } catch (e) {
      return const Failure('Verification failed. Please check the OTP.');
    }
  }

  @override
  Future<Result<bool, String>> resendOtp(String email) async {
    try {
      final response = await _remoteDataSource.resendOtp(email);
      return Success(response.isSuccess);
    } catch (e) {
      return const Failure('Failed to resend OTP');
    }
  }

  @override
  Future<Result<UserEntity, String>> updateProfile(String token, UserEntity user) async {
    try {
      final model = User(
        id: user.id,
        firstName: user.firstName,
        lastName: user.lastName,
        email: user.email,
        userName: user.userName,
        phoneNumber: user.phoneNumber,
      );
      final response = await _remoteDataSource.editUserProfile(token, model);
      if (response.isSuccess) {
        final updated = response.data != null ? User.fromJson(response.data) : model;
        return Success(_mapUserToEntity(updated));
      }
      return Failure(response.message ?? 'Failed to update profile');
    } catch (e) {
      return const Failure('Failed to update profile');
    }
  }

  @override
  Future<Result<bool, String>> changePassword(
    String token,
    String oldPassword,
    String newPassword,
    String confirmPassword,
  ) async {
    try {
      final body = {
        'oldPassword': EncryptionUtils.encryptPassword(oldPassword),
        'newPassword': EncryptionUtils.encryptPassword(newPassword),
        'confirmPassword': EncryptionUtils.encryptPassword(confirmPassword),
      };
      final response = await _remoteDataSource.changePassword(token, body);
      if (response.isSuccess) {
        return const Success(true);
      }
      return Failure(response.message ?? 'Failed to change password');
    } catch (e) {
      return const Failure('Failed to change password');
    }
  }

  UserEntity _mapUserToEntity(User user) {
    return UserEntity(
      id: user.id,
      firstName: user.firstName,
      lastName: user.lastName,
      email: user.email,
      userName: user.userName,
      phoneNumber: user.phoneNumber,
    );
  }
}
