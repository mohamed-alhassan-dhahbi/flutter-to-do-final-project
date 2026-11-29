import 'package:dartz/dartz.dart';
import 'package:todo_app_2026/core/failures/failures.dart';
import 'package:todo_app_2026/features/auth/domain/entities/user_entity.dart';

abstract class UserRepository {
  Future<Either<Failure, Unit>> registerUser(UserEntity user);
  Future<Either<Failure, Unit>> updateUser(UserEntity user);

  Future<Either<Failure, Unit>> signIn(UserEntity user);
  Future<Either<Failure, Unit>> signOut();

  // ---- Profile ----
  Future<Either<Failure, UserEntity>> getCurrentUser();
  Future<Either<Failure, Unit>> changeEmail(
      String newEmail, String currentPassword);
  Future<Either<Failure, Unit>> changePassword(
      String newPassword, String currentPassword);
  Future<Either<Failure, Unit>> deleteAccount(String currentPassword);
  Future<Either<Failure, Unit>> deactivateAccount(String currentPassword);
}