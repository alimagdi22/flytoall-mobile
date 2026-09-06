import 'package:flutter_test/flutter_test.dart';
import 'package:flytoall_mobile/core/common/result.dart';
import 'package:flytoall_mobile/features/auth/domain/entities/user_entity.dart';
import 'package:flytoall_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:flytoall_mobile/features/auth/domain/usecases/login_usecase.dart';
import 'package:flytoall_mobile/models/auth_models.dart';

class MockAuthRepository implements AuthRepository {
  bool shouldSucceed = true;
  String token = 'fake_jwt_token';
  String errorMessage = 'Invalid credentials';

  @override
  Future<Result<String, String>> login(String email, String password) async {
    if (shouldSucceed) {
      return Success(token);
    } else {
      return Failure(errorMessage);
    }
  }

  @override
  Future<Result<bool, String>> changePassword(String token, String oldPassword, String newPassword, String confirmPassword) async {
    return const Success(true);
  }

  @override
  Future<Result<bool, String>> forgotPassword(String email) async {
    return const Success(true);
  }

  @override
  Future<Result<UserEntity, String>> getUserProfile(String token) async {
    return const Success(UserEntity(firstName: 'John', lastName: 'Doe', email: 'john@example.com', userName: 'johndoe'));
  }

  @override
  Future<Result<bool, String>> register(RegisterRequest request) async {
    return const Success(true);
  }

  @override
  Future<Result<bool, String>> resendOtp(String email) async {
    return const Success(true);
  }

  @override
  Future<Result<UserEntity, String>> updateProfile(String token, UserEntity user) async {
    return Success(user);
  }

  @override
  Future<Result<String?, String>> verifyOtp(String otp, String email) async {
    return Success(token);
  }
}

void main() {
  late MockAuthRepository mockRepository;
  late LoginUseCase loginUseCase;

  setUp(() {
    mockRepository = MockAuthRepository();
    loginUseCase = LoginUseCase(mockRepository);
  });

  test('LoginUseCase returns token on success', () async {
    mockRepository.shouldSucceed = true;
    final result = await loginUseCase('test@example.com', 'password123');

    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull, equals('fake_jwt_token'));
  });

  test('LoginUseCase returns failure message when login fails', () async {
    mockRepository.shouldSucceed = false;
    final result = await loginUseCase('test@example.com', 'wrong_pass');

    expect(result.isFailure, isTrue);
    expect(result.errorOrNull, equals('Invalid credentials'));
  });
}
