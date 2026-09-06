import '../../../../core/common/result.dart';
import '../../../../models/auth_models.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Result<String, String>> login(String email, String password);
  Future<Result<bool, String>> register(RegisterRequest request);
  Future<Result<UserEntity, String>> getUserProfile(String token);
  Future<Result<bool, String>> forgotPassword(String email);
  Future<Result<String?, String>> verifyOtp(String otp, String email);
  Future<Result<bool, String>> resendOtp(String email);
  Future<Result<UserEntity, String>> updateProfile(String token, UserEntity user);
  Future<Result<bool, String>> changePassword(
    String token,
    String oldPassword,
    String newPassword,
    String confirmPassword,
  );
}
