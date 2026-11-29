import 'package:dartz/dartz.dart';
import 'package:todo_app_2026/core/failures/failures.dart';
import 'package:todo_app_2026/features/auth/domain/repositories/user_repository.dart';

class ChangeEmailUseCase {
  final UserRepository userRepository;

  ChangeEmailUseCase(this.userRepository);

  Future<Either<Failure, Unit>> call(
      String newEmail, String currentPassword) async {
    return await userRepository.changeEmail(newEmail, currentPassword);
  }
}