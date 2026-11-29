import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:todo_app_2026/core/exceptions/task_exceptions.dart';
import 'package:todo_app_2026/core/firebase/auth_service.dart';
import 'package:todo_app_2026/features/tasks/data/models/task_model.dart';

abstract class TaskRemoteDataSource {
  Future<List<TaskModel>> getTasks();
  Future<TaskModel> getTaskById(String id);
  Future<void> addTask(TaskModel task);
  Future<void> updateTask(TaskModel task);
  Future<void> deleteTask(String id);
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  final FirebaseFirestore firestore;
  final AuthService authService;

  TaskRemoteDataSourceImpl({
    required this.firestore,
    required this.authService,
  });

  /// users/{uid}/tasks : chaque utilisateur n'a accès qu'à ses tâches.
  CollectionReference<Map<String, dynamic>> get _tasks {
    final uid = authService.currentUser?.uid;
    if (uid == null) throw TaskNotAuthenticatedException();
    return firestore.collection('users').doc(uid).collection('tasks');
  }

  @override
  Future<List<TaskModel>> getTasks() async {
    final snapshot = await _tasks.orderBy('createdAt', descending: true).get();
    return snapshot.docs.map(TaskModel.fromFirestore).toList();
  }

  @override
  Future<TaskModel> getTaskById(String id) async {
    final doc = await _tasks.doc(id).get();
    if (!doc.exists) throw TaskNotFoundException();
    return TaskModel.fromFirestore(doc);
  }

  @override
  Future<void> addTask(TaskModel task) async {
    // add() laisse Firestore générer l'id du document.
    await _tasks.add(task.toMap());
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    // On ne réécrit pas createdAt : la date de création ne change jamais.
    final data = task.toMap()..remove('createdAt');
    await _tasks.doc(task.id).update(data);
  }

  @override
  Future<void> deleteTask(String id) async {
    await _tasks.doc(id).delete();
  }
}
