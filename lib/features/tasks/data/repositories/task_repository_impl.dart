import 'package:dartz/dartz.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:todo_app_2026/core/exceptions/task_exceptions.dart';
import 'package:todo_app_2026/core/failures/failures.dart';
import 'package:todo_app_2026/core/failures/task_failures.dart';
import 'package:todo_app_2026/core/network/network_info.dart';
import 'package:todo_app_2026/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:todo_app_2026/features/tasks/data/models/task_model.dart';
import 'package:todo_app_2026/features/tasks/domain/entities/task_entity.dart';
import 'package:todo_app_2026/features/tasks/domain/repositories/task_repository.dart';
import 'dart:async';

class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource remoteDataSource;
  final NetwortkInfo networkInfo;

  TaskRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  /// Vérifie la connexion, exécute l'action et transforme les exceptions
  /// en Failure (même modèle que UserRepositoryImpl).
  Future<Either<Failure, T>> _safeCall<T>(Future<T> Function() action) async {
    try {
      // Firestore gère déjà le hors-ligne : pas de test de connexion avant.
      return Right(await action().timeout(const Duration(seconds: 10)));
    } on TimeoutException {
      return Left(OfflineFailure());
    } on TaskNotAuthenticatedException {
      return Left(TaskNotAuthenticatedFailure());
    } on TaskNotFoundException {
      return Left(TaskNotFoundFailure());
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return Left(TaskPermissionFailure());
      if (e.code == 'not-found') return Left(TaskNotFoundFailure());
      if (e.code == 'unavailable') return Left(OfflineFailure());
      return Left(ServerFailure());
    } catch (_) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<TaskEntity>>> getTasks() {
    return _safeCall<List<TaskEntity>>(() async {
      final models = await remoteDataSource.getTasks();
      // On ignore les tâches marquées isDeleted (au cas où quelqu'un utilise le drapeau).
      return models.where((t) => !t.isDeleted).toList();
    });
  }

  @override
  Future<Either<Failure, TaskEntity>> getTaskById(String id) {
    return _safeCall<TaskEntity>(() => remoteDataSource.getTaskById(id));
  }

  @override
  Future<Either<Failure, Unit>> addTask(TaskEntity task) {
    return _safeCall<Unit>(() async {
      await remoteDataSource.addTask(TaskModel.fromEntity(task));
      return unit;
    });
  }

  @override
  Future<Either<Failure, Unit>> updateTask(TaskEntity task) {
    return _safeCall<Unit>(() async {
      await remoteDataSource.updateTask(TaskModel.fromEntity(task));
      return unit;
    });
  }

  @override
  Future<Either<Failure, Unit>> deleteTask(TaskEntity task) {
    return _safeCall<Unit>(() async {
      await remoteDataSource.deleteTask(task.id);
      return unit;
    });
  }
}
