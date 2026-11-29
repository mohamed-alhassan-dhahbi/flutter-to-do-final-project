import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:todo_app_2026/core/strings/task_strings.dart';
import 'package:todo_app_2026/core/utils/snack_bar_message.dart';
import 'package:todo_app_2026/core/widgets/loading_widget.dart';
import 'package:todo_app_2026/features/categories/presentation/blocs/categories/categories_bloc.dart';
import 'package:todo_app_2026/features/tasks/domain/entities/task_entity.dart';
import 'package:todo_app_2026/features/tasks/presentation/blocs/tasks/tasks_bloc.dart';
import 'package:todo_app_2026/features/tasks/presentation/widgets/confirm_delete_dialog.dart';
import 'package:todo_app_2026/features/tasks/presentation/widgets/task_screen_header.dart';

class DetailTaskScreen extends StatefulWidget {
  /// Paramètre :id de la route /detail_task/:id
  final String taskId;

  const DetailTaskScreen({super.key, required this.taskId});

  @override
  State<DetailTaskScreen> createState() => _DetailTaskScreenState();
}

class _DetailTaskScreenState extends State<DetailTaskScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TasksBloc>().add(LoadTaskByIdEvent(widget.taskId));
    context.read<CategoriesBloc>().add(LoadCategoriesEvent());
  }

  String _formatDate(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TasksBloc, TasksState>(
      listenWhen: (previous, current) =>
          previous.actionStatus != current.actionStatus,
      listener: (context, state) {
        if (!isTopRoute(context)) return;
        if (state.actionStatus == TaskActionStatus.success) {
          // Quand cet écran est au-dessus, le seul succès possible est la suppression.
          SnackBarMessage().showSuccessSnackBar(
            message: state.message ?? TASK_DELETE_SUCCESS,
            context: context,
          );
          goBackFromTaskScreen(context);
        } else if (state.actionStatus == TaskActionStatus.failure) {
          SnackBarMessage().showErrorSnackBar(
            message: state.message ?? TASK_UNKNOWN_ERROR,
            context: context,
          );
        }
      },
      child: SingleChildScrollView(
        child: Column(
          children: [
            const TaskScreenHeader(title: TASK_DETAIL_TITLE),
            BlocBuilder<TasksBloc, TasksState>(
              builder: (context, state) {
                final task = state.selectedTask;
                if (task == null || task.id != widget.taskId) {
                  if (state.detailStatus == TasksStatus.failure) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(state.message ?? TASK_NOT_FOUND),
                    );
                  }
                  return const LoadingWidget();
                }
                return _buildDetail(context, task);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetail(BuildContext context, TaskEntity task) {
    final theme = Theme.of(context);
    final description = task.description;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Chip(
                label: Text(
                  task.isCompleted ? TASK_STATUS_DONE : TASK_STATUS_TODO,
                ),
                avatar: Icon(
                  task.isCompleted
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                ),
              ),
              if (task.categoryId != null)
                Builder(
                  builder: (context) {
                    final category = categoriesFromState(
                      context.watch<CategoriesBloc>().state,
                    ).where((c) => c.id == task.categoryId).firstOrNull;
                    if (category == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Chip(
                        label: Text(category.name),
                        avatar: CircleAvatar(
                          backgroundColor: Color(category.colorValue),
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 12),
              Text(task.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                (description != null && description.isNotEmpty)
                    ? description
                    : TASK_NO_DESCRIPTION,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 12),
              Text(
                '$TASK_CREATED_AT ${_formatDate(task.createdAt)}',
                style: theme.textTheme.bodySmall,
              ),
              const Divider(height: 32),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    icon: const Icon(Icons.done_all),
                    label: Text(
                      task.isCompleted ? TASK_MARK_TODO : TASK_MARK_DONE,
                    ),
                    onPressed: () => context.read<TasksBloc>().add(
                      ToggleTaskCompletedEvent(task),
                    ),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.edit),
                    label: const Text(TASK_EDIT_BUTTON),
                    onPressed: () => context.pushNamed(
                      'edit_task',
                      pathParameters: {'id': task.id},
                    ),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.delete),
                    label: const Text(TASK_DELETE_BUTTON),
                    onPressed: () async {
                      final confirmed = await showConfirmDeleteDialog(context);
                      if (!confirmed || !context.mounted) return;
                      context.read<TasksBloc>().add(DeleteTaskEvent(task));
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
