part of 'tasks_bloc.dart';

/// État du chargement (liste ou détail).
enum TasksStatus { initial, loading, loaded, failure }

/// État de la dernière action (ajout, modification, suppression).
enum TaskActionStatus { idle, inProgress, success, failure }

class TasksState extends Equatable {
  /// Chargement de la liste.
  final TasksStatus status;
  final List<TaskEntity> tasks;

  /// Chargement d'une tâche (détail / modification).
  final TasksStatus detailStatus;
  final TaskEntity? selectedTask;

  /// Résultat de la dernière action.
  final TaskActionStatus actionStatus;

  /// Message à afficher (erreur ou succès). Remis à null à chaque nouvel état.
  final String? message;

  const TasksState({
    this.status = TasksStatus.initial,
    this.tasks = const [],
    this.detailStatus = TasksStatus.initial,
    this.selectedTask,
    this.actionStatus = TaskActionStatus.idle,
    this.message,
  });

  TasksState copyWith({
    TasksStatus? status,
    List<TaskEntity>? tasks,
    TasksStatus? detailStatus,
    TaskEntity? selectedTask,
    bool clearSelectedTask = false,
    TaskActionStatus? actionStatus,
    String? message,
  }) {
    return TasksState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      detailStatus: detailStatus ?? this.detailStatus,
      selectedTask: clearSelectedTask
          ? null
          : (selectedTask ?? this.selectedTask),
      actionStatus: actionStatus ?? this.actionStatus,
      // Volontaire : le message n'est PAS conservé d'un état à l'autre.
      message: message,
    );
  }

  @override
  List<Object?> get props => [
    status,
    tasks,
    detailStatus,
    selectedTask,
    actionStatus,
    message,
  ];
}
