import 'package:equatable/equatable.dart';

class TaskEntity extends Equatable {
  final String id;
  final String title;
  final String? description;
  final bool isCompleted;
  final bool isDeleted;
  final DateTime createdAt;

  /// Catégorie de la tâche (null = sans catégorie). Utilisé en phase 2.
  final String? categoryId;

  const TaskEntity({
    required this.id,
    required this.title,
    this.description,
    this.isCompleted = false,
    this.isDeleted = false,
    required this.createdAt,
    this.categoryId,
  });


  TaskEntity copyWith({
    String? title,
    String? description,
    bool? isCompleted,
    bool? isDeleted,
    String? categoryId,
    bool clearDescription = false,
    bool clearCategoryId = false,
  }) {
    return TaskEntity(
      id: id,
      title: title ?? this.title,
      description: clearDescription ? null : (description ?? this.description),
      isCompleted: isCompleted ?? this.isCompleted,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt,
      categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    isCompleted,
    isDeleted,
    createdAt,
    categoryId,
  ];
}
