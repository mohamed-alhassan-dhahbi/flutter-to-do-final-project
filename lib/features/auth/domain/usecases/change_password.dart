import 'package:dartz/dartz.dart';
import 'package:todo_app_2026/core/failures/failures.dart';
import 'package:todo_app_2026/features/auth/domain/repositories/user_repository.dart';

class ChangePasswordUseCase {
  final UserRepository userRepository;

  ChangePasswordUseCase(this.userRepository);

  Future<Either<Failure, Unit>> call(
      String newPassword, String currentPassword) async {
    return await userRepository.changePassword(newPassword, currentPassword);
  }
}