import '../../../../core/common/result.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class GetUserProfileUseCase {
  final AuthRepository repository;

  GetUserProfileUseCase(this.repository);

  Future<Result<UserEntity, String>> call(String token) {
    return repository.getUserProfile(token);
  }
}
