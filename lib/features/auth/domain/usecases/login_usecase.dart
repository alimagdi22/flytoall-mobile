import '../../../../core/common/result.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<Result<String, String>> call(String email, String password) {
    return repository.login(email, password);
  }
}
