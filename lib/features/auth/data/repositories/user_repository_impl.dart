import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:todo_app_2026/core/failures/auth_failures.dart';
import 'package:todo_app_2026/core/failures/failures.dart';
import 'package:todo_app_2026/core/firebase/auth_service.dart';
import 'package:todo_app_2026/core/network/network_info.dart';
import 'package:todo_app_2026/features/auth/data/datasources/user_data_source.dart';
import 'package:todo_app_2026/features/auth/data/models/user_model.dart';
import 'package:todo_app_2026/features/auth/domain/entities/user_entity.dart';
import 'package:todo_app_2026/features/auth/domain/repositories/user_repository.dart';
import 'package:todo_app_2026/core/failures/profile_failures.dart';


class UserRepositoryImpl implements UserRepository {
  final UserDataSource userDataSource;
  final NetwortkInfo networkInfo;
  final AuthService authService;

  UserRepositoryImpl({
    required this.userDataSource,
    required this.networkInfo,
    required this.authService,
  });

  @override
  Future<Either<Failure, Unit>> registerUser(
    UserEntity user,
  ) async {
    //Adapter entity -> model
    UserModel userModel = UserModel(
      uid: user.uid,
      name: user.name,
      email: user.email,
      profileURL: user.profilURL,
      password: user.password,
    );

    if (await networkInfo.isConnected) {
      try {
        final credential = await userDataSource.registerUser(
          userModel,
        );
        return const Right(unit);
      } on FirebaseAuthException catch (e) {
        if (e.code == 'weak-password') {
          return Left(RegisterUserWeakPwdFailure());
        } else if (e.code == 'email-already-in-use') {
          return Left(RegisterUserUsedEmailFailure());
        } else {
          return Left(RegisterUserFailure() as Failure);
        }
      } catch (e) {
        return Left(RegisterUserFailure() as Failure);
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> signIn(UserEntity user) async {
    //Adapter
    UserModel userModel = UserModel(
      uid: user.uid,
      name: user.name,
      email: user.email,
      profileURL: user.profilURL,
      password: user.password,
    );

    if (await networkInfo.isConnected) {
      try {
        final credential = await userDataSource.signInUser(
          userModel,
        );
        return Right(unit);
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-not-found') {
          return Left(SignInUserNotFoundFailure() as Failure);
        } else if (e.code == 'wrong-password') {
          return Left(SignInWrongPwdFailure() as Failure);
        } else if (e.code == 'invalid-credential') {
          return Left(InvalidCredentialFailure());
         } else {
          return Left(SignInFailure() as Failure);
        }
      } catch (e) {
        return Left(SignInFailure() as Failure);
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> signOut() async {
    if (await networkInfo.isConnected) {
      await authService.signOut();
      return Right(unit);
    } else {
      return Left(OfflineFailure());
    }
  }

    @override
  Future<Either<Failure, Unit>> updateUser(UserEntity user) {
    final userModel = UserModel(
      uid: user.uid,
      name: user.name,
      email: user.email,
      profileURL: user.profilURL,
      password: user.password,
    );
    return _runProfileAction(() => userDataSource.updateProfile(userModel));
  }

  // ---- Profile ----
  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    try {
      // offline: show the cached user instead of failing
      final user = await userDataSource.getCurrentUser(
        refresh: await networkInfo.isConnected,
      );
      return Right(user);
    } on FirebaseException catch (e) {
      return Left(_mapProfileError(e));
    } catch (_) {
      return Left(ProfileFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> changeEmail(
    String newEmail,
    String currentPassword,
  ) {
    return _runProfileAction(
      () => userDataSource.changeEmail(newEmail, currentPassword),
    );
  }

  @override
  Future<Either<Failure, Unit>> changePassword(
    String newPassword,
    String currentPassword,
  ) {
    return _runProfileAction(
      () => userDataSource.changePassword(newPassword, currentPassword),
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteAccount(String currentPassword) {
    return _runProfileAction(
      () => userDataSource.deleteAccount(currentPassword),
    );
  }

  @override
  Future<Either<Failure, Unit>> deactivateAccount(String currentPassword) {
    return _runProfileAction(
      () => userDataSource.deactivateAccount(currentPassword),
    );
  }

  // network check + error handling shared by all profile writes
  Future<Either<Failure, Unit>> _runProfileAction(
    Future<void> Function() action,
  ) async {
    if (!await networkInfo.isConnected) {
      return Left(OfflineFailure());
    }
    try {
      await action();
      return const Right(unit);
    } on FirebaseException catch (e) {
      // FirebaseAuthException and Firestore errors
      return Left(_mapProfileError(e));
    } catch (_) {
      return Left(ProfileFailure());
    }
  }

  Failure _mapProfileError(FirebaseException e) {
    switch (e.code) {
      case 'wrong-password':
      case 'invalid-credential':
        return ProfileWrongPasswordFailure();
      case 'email-already-in-use':
        return ProfileEmailUsedFailure();
      case 'invalid-email':
      case 'invalid-new-email':
        return ProfileInvalidEmailFailure();
      case 'weak-password':
        return ProfileWeakPasswordFailure();
      case 'network-request-failed':
      case 'unavailable':
        return OfflineFailure();
      default:
        return ProfileFailure();
    }
  }
}