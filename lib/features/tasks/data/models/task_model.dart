import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:todo_app_2026/features/tasks/domain/entities/task_entity.dart';

/// Modèle = entité + connaissance du format Firestore.
class TaskModel extends TaskEntity {
  const TaskModel({
    required super.id,
    required super.title,
    super.description,
    super.isCompleted = false,
    super.isDeleted = false,
    required super.createdAt,
    super.categoryId,
  });

  factory TaskModel.fromEntity(TaskEntity task) {
    return TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      isCompleted: task.isCompleted,
      isDeleted: task.isDeleted,
      createdAt: task.createdAt,
      categoryId: task.categoryId,
    );
  }

  /// Document Firestore -> TaskModel. L'id vient du document, pas des champs.
  factory TaskModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final created = data['createdAt'];
    return TaskModel(
      id: doc.id,
      title: (data['title'] as String?) ?? '',
      description: data['description'] as String?,
      isCompleted: (data['isCompleted'] as bool?) ?? false,
      isDeleted: (data['isDeleted'] as bool?) ?? false,
      createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
      categoryId: data['categoryId'] as String?,
    );
  }

  /// TaskModel -> Map Firestore (champs définis dans le contrat de l'équipe).
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'isDeleted': isDeleted,
      'createdAt': Timestamp.fromDate(createdAt),
      'categoryId': categoryId,
    };
  }
}
