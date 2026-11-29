part of 'tasks_bloc.dart';

abstract class TasksEvent extends Equatable {
  const TasksEvent();

  @override
  List<Object?> get props => [];
}

/// Charge (ou recharge) la liste des tâches.
class LoadTasksEvent extends TasksEvent {
  const LoadTasksEvent();
}

/// Charge une seule tâche (écrans détail et modification).
class LoadTaskByIdEvent extends TasksEvent {
  final String id;
  const LoadTaskByIdEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class AddTaskEvent extends TasksEvent {
  final TaskEntity task;
  const AddTaskEvent(this.task);

  @override
  List<Object?> get props => [task];
}

class UpdateTaskEvent extends TasksEvent {
  final TaskEntity task;
  const UpdateTaskEvent(this.task);

  @override
  List<Object?> get props => [task];
}

class DeleteTaskEvent extends TasksEvent {
  final TaskEntity task;
  const DeleteTaskEvent(this.task);

  @override
  List<Object?> get props => [task];
}

/// Inverse isCompleted (case à cocher).
class ToggleTaskCompletedEvent extends TasksEvent {
  final TaskEntity task;
  const ToggleTaskCompletedEvent(this.task);

  @override
  List<Object?> get props => [task];
}
