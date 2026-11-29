import 'package:dartz/dartz.dart';
import 'package:todo_app_2026/core/failures/failures.dart';
import 'package:todo_app_2026/features/auth/domain/entities/user_entity.dart';
import 'package:todo_app_2026/features/auth/domain/repositories/user_repository.dart';

class GetCurrentUserUseCase {
  final UserRepository userRepository;

  GetCurrentUserUseCase(this.userRepository);

  Future<Either<Failure, UserEntity>> call() async {
    return await userRepository.getCurrentUser();
  }
}