import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app_2026/core/failures/failures.dart';
import 'package:todo_app_2026/core/failures/task_failures.dart';
import 'package:todo_app_2026/core/strings/failures.dart';
import 'package:todo_app_2026/core/strings/task_strings.dart';
import 'package:todo_app_2026/features/tasks/domain/entities/task_entity.dart';
import 'package:todo_app_2026/features/tasks/domain/usecases/add_task.dart';
import 'package:todo_app_2026/features/tasks/domain/usecases/delete_task.dart';
import 'package:todo_app_2026/features/tasks/domain/usecases/get_task.dart';
import 'package:todo_app_2026/features/tasks/domain/usecases/get_tasks.dart';
import 'package:todo_app_2026/features/tasks/domain/usecases/update_task.dart';

part 'tasks_event.dart';
part 'tasks_state.dart';

class TasksBloc extends Bloc<TasksEvent, TasksState> {
  final GetTasks getTasksUseCase;
  final GetTaskById getTaskByIdUseCase;
  final AddTask addTaskUseCase;
  final UpdateTask updateTaskUseCase;
  final DeleteTask deleteTaskUseCase;

  TasksBloc({
    required this.getTasksUseCase,
    required this.getTaskByIdUseCase,
    required this.addTaskUseCase,
    required this.updateTaskUseCase,
    required this.deleteTaskUseCase,
  }) : super(const TasksState()) {
    on<LoadTasksEvent>(_onLoadTasks);
    on<LoadTaskByIdEvent>(_onLoadTaskById);
    on<AddTaskEvent>(_onAddTask);
    on<UpdateTaskEvent>(_onUpdateTask);
    on<DeleteTaskEvent>(_onDeleteTask);
    on<ToggleTaskCompletedEvent>(_onToggleTask);
  }

  // ---------------------------------------------------------------- LIRE
  Future<void> _onLoadTasks(
    LoadTasksEvent event,
    Emitter<TasksState> emit,
  ) async {
    // On vide la liste : évite d'afficher les tâches d'un ancien utilisateur.
    emit(state.copyWith(status: TasksStatus.loading, tasks: const []));
    final result = await getTasksUseCase();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: TasksStatus.failure,
          message: _mapFailureToMessage(failure),
        ),
      ),
      (tasks) => emit(
        state.copyWith(status: TasksStatus.loaded, tasks: tasks),
      ),
    );
  }

  Future<void> _onLoadTaskById(
    LoadTaskByIdEvent event,
    Emitter<TasksState> emit,
  ) async {
    emit(state.copyWith(detailStatus: TasksStatus.loading));
    final result = await getTaskByIdUseCase(event.id);
    result.fold(
      (failure) => emit(
        state.copyWith(
          detailStatus: TasksStatus.failure,
          clearSelectedTask: true,
          message: _mapFailureToMessage(failure),
        ),
      ),
      (task) => emit(
        state.copyWith(
          detailStatus: TasksStatus.loaded,
          selectedTask: task,
        ),
      ),
    );
  }

  // --------------------------------------------------------------- AJOUTER
  Future<void> _onAddTask(
    AddTaskEvent event,
    Emitter<TasksState> emit,
  ) async {
    emit(state.copyWith(actionStatus: TaskActionStatus.inProgress));
    final result = await addTaskUseCase(event.task);
    await result.fold<Future<void>>(
      (failure) async => emit(
        state.copyWith(
          actionStatus: TaskActionStatus.failure,
          message: _mapFailureToMessage(failure),
        ),
      ),
      (_) async {
        emit(
          state.copyWith(
            actionStatus: TaskActionStatus.success,
            message: TASK_ADD_SUCCESS,
          ),
        );
        // On ne connaît pas l'id généré par Firestore : on recharge la liste.
        await _reloadSilently(emit);
      },
    );
  }

  // ------------------------------------------------------------- MODIFIER
  Future<void> _onUpdateTask(
    UpdateTaskEvent event,
    Emitter<TasksState> emit,
  ) async {
    emit(state.copyWith(actionStatus: TaskActionStatus.inProgress));
    final result = await updateTaskUseCase(event.task);
    result.fold(
      (failure) => emit(
        state.copyWith(
          actionStatus: TaskActionStatus.failure,
          message: _mapFailureToMessage(failure),
        ),
      ),
      (_) => emit(
        state.copyWith(
          tasks: _replaceTask(state.tasks, event.task),
          selectedTask: state.selectedTask?.id == event.task.id
              ? event.task
              : null,
          actionStatus: TaskActionStatus.success,
          message: TASK_UPDATE_SUCCESS,
        ),
      ),
    );
  }

  /// Case à cocher : modification silencieuse (pas de SnackBar de succès).
   Future<void> _onToggleTask(
    ToggleTaskCompletedEvent event,
    Emitter<TasksState> emit,
  ) async {
    final updated = event.task.copyWith(isCompleted: !event.task.isCompleted);

    // 1. On met l'écran à jour tout de suite.
    emit(
      state.copyWith(
        tasks: _replaceTask(state.tasks, updated),
        selectedTask: state.selectedTask?.id == updated.id ? updated : null,
        actionStatus: TaskActionStatus.idle,
      ),
    );

    // 2. On enregistre sur Firestore ; en cas d'échec on annule.
    final result = await updateTaskUseCase(updated);
    result.fold(
      (failure) => emit(
        state.copyWith(
          tasks: _replaceTask(state.tasks, event.task),
          selectedTask: state.selectedTask?.id == updated.id
              ? event.task
              : null,
          actionStatus: TaskActionStatus.failure,
          message: _mapFailureToMessage(failure),
        ),
      ),
      (_) {},
    );
  }
  // ------------------------------------------------------------ SUPPRIMER
  Future<void> _onDeleteTask(
    DeleteTaskEvent event,
    Emitter<TasksState> emit,
  ) async {
    emit(state.copyWith(actionStatus: TaskActionStatus.inProgress));
    final result = await deleteTaskUseCase(event.task);
    result.fold(
      (failure) => emit(
        state.copyWith(
          actionStatus: TaskActionStatus.failure,
          message: _mapFailureToMessage(failure),
        ),
      ),
      (_) => emit(
        state.copyWith(
          tasks: state.tasks.where((t) => t.id != event.task.id).toList(),
          clearSelectedTask: state.selectedTask?.id == event.task.id,
          actionStatus: TaskActionStatus.success,
          message: TASK_DELETE_SUCCESS,
        ),
      ),
    );
  }

  // ------------------------------------------------------------- OUTILS
  /// Recharge la liste sans afficher de spinner.
  Future<void> _reloadSilently(Emitter<TasksState> emit) async {
    final result = await getTasksUseCase();
    result.fold(
      (_) {},
      (tasks) => emit(
        state.copyWith(status: TasksStatus.loaded, tasks: tasks),
      ),
    );
  }

  List<TaskEntity> _replaceTask(List<TaskEntity> tasks, TaskEntity updated) {
    return tasks.map((t) => t.id == updated.id ? updated : t).toList();
  }

  String _mapFailureToMessage(Failure failure) {
    if (failure is OfflineFailure) return OFFLINE_FAILURE_MESSAGE;
    if (failure is TaskNotFoundFailure) return TASK_NOT_FOUND;
    if (failure is TaskNotAuthenticatedFailure) return TASK_NOT_AUTHENTICATED;
    if (failure is TaskPermissionFailure) return TASK_PERMISSION_DENIED;
    if (failure is ServerFailure) return SERVER_FAILURE_MESSAGE;
    return TASK_UNKNOWN_ERROR;
  }
}
