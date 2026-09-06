import '../../../../core/common/result.dart';
import '../../../../models/auth_models.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  Future<Result<bool, String>> call(RegisterRequest request) {
    return repository.register(request);
  }
}
