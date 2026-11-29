import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:todo_app_2026/core/strings/task_strings.dart';
import 'package:todo_app_2026/core/utils/snack_bar_message.dart';
import 'package:todo_app_2026/core/widgets/loading_widget.dart';
import 'package:todo_app_2026/features/categories/presentation/blocs/categories/categories_bloc.dart';
import 'package:todo_app_2026/features/tasks/presentation/blocs/tasks/tasks_bloc.dart';
import 'package:todo_app_2026/features/tasks/presentation/widgets/confirm_delete_dialog.dart';
import 'package:todo_app_2026/features/tasks/presentation/widgets/task_screen_header.dart';
import 'package:todo_app_2026/features/tasks/presentation/widgets/task_tile.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  @override
  void initState() {
    super.initState();
    // À chaque ouverture de l'écran, on charge les tâches depuis Firestore.
    context.read<TasksBloc>().add(const LoadTasksEvent());
    // Les catégories servent à afficher l'étiquette de chaque tâche.
    context.read<CategoriesBloc>().add(LoadCategoriesEvent());
  }

  void _onActionChanged(BuildContext context, TasksState state) {
    if (!isTopRoute(context)) return;
    if (state.actionStatus == TaskActionStatus.failure) {
      SnackBarMessage().showErrorSnackBar(
        message: state.message ?? TASK_UNKNOWN_ERROR,
        context: context,
      );
    } else if (state.actionStatus == TaskActionStatus.success) {
      SnackBarMessage().showSuccessSnackBar(
        message: state.message ?? '',
        context: context,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.pushNamed('add_task'),
        child: const Icon(Icons.add),
      ),
      body: BlocListener<TasksBloc, TasksState>(
        listenWhen: (previous, current) =>
            previous.actionStatus != current.actionStatus,
        listener: _onActionChanged,
        child: BlocBuilder<TasksBloc, TasksState>(
          builder: (context, state) {
            switch (state.status) {
              case TasksStatus.initial:
              case TasksStatus.loading:
                return const LoadingWidget();
              case TasksStatus.failure:
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.message ?? TASK_UNKNOWN_ERROR),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => context.read<TasksBloc>().add(
                          const LoadTasksEvent(),
                        ),
                        child: const Text(TASK_RETRY_BUTTON),
                      ),
                    ],
                  ),
                );
              case TasksStatus.loaded:
                if (state.tasks.isEmpty) {
                  return const Center(
                    child: Text(TASK_EMPTY_LIST, textAlign: TextAlign.center),
                  );
                }
                final categories = categoriesFromState(
                  context.watch<CategoriesBloc>().state,
                );
                return ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 80),
                  itemCount: state.tasks.length,
                  itemBuilder: (context, index) {
                    final task = state.tasks[index];
                    final category = categories
                        .where((c) => c.id == task.categoryId)
                        .firstOrNull;
                    return TaskTile(
                      task: task,
                      category: category,
                      onTap: () => context.pushNamed(
                        'detail_task',
                        pathParameters: {'id': task.id},
                      ),
                      onEdit: () => context.pushNamed(
                        'edit_task',
                        pathParameters: {'id': task.id},
                      ),
                      onToggle: () => context.read<TasksBloc>().add(
                        ToggleTaskCompletedEvent(task),
                      ),
                      onDelete: () async {
                        final confirmed = await showConfirmDeleteDialog(
                          context,
                        );
                        if (!confirmed || !context.mounted) return;
                        context.read<TasksBloc>().add(DeleteTaskEvent(task));
                      },
                    );
                  },
                );
            }
          },
        ),
      ),
    );
  }
}
