import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app_2026/core/strings/task_strings.dart';
import 'package:todo_app_2026/core/utils/snack_bar_message.dart';
import 'package:todo_app_2026/core/widgets/loading_widget.dart';
import 'package:todo_app_2026/features/categories/domain/entities/category_entity.dart';
import 'package:todo_app_2026/features/categories/presentation/blocs/categories/categories_bloc.dart';
import 'package:todo_app_2026/features/tasks/presentation/blocs/tasks/tasks_bloc.dart';
import 'package:todo_app_2026/features/tasks/presentation/widgets/task_form.dart';
import 'package:todo_app_2026/features/tasks/presentation/widgets/task_screen_header.dart';

class EditTaskScreen extends StatefulWidget {
  /// Paramètre :id de la route /edit_task/:id
  final String taskId;

  const EditTaskScreen({super.key, required this.taskId});

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TasksBloc>().add(LoadTaskByIdEvent(widget.taskId));
    context.read<CategoriesBloc>().add(LoadCategoriesEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TasksBloc, TasksState>(
      listenWhen: (previous, current) =>
          previous.actionStatus != current.actionStatus,
      listener: (context, state) {
        if (!isTopRoute(context)) return;
        if (state.actionStatus == TaskActionStatus.success) {
          SnackBarMessage().showSuccessSnackBar(
            message: state.message ?? TASK_UPDATE_SUCCESS,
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
            const TaskScreenHeader(title: TASK_EDIT_TITLE),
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
                return TaskForm(
                  initialTitle: task.title,
                  initialDescription: task.description ?? '',
                  initialCategoryId: task.categoryId,
                  categories: context.select<CategoriesBloc, List<CategoryEntity>>(
                    (bloc) => categoriesFromState(bloc.state),
                  ),
                  submitLabel: TASK_SAVE_BUTTON,
                  isLoading: state.actionStatus == TaskActionStatus.inProgress,
                  onSubmit: (title, description, categoryId) {
                    final updated = task.copyWith(
                      title: title,
                      description: description,
                      clearDescription: description == null,
                      categoryId: categoryId,
                      clearCategoryId: categoryId == null,
                    );
                    context.read<TasksBloc>().add(UpdateTaskEvent(updated));
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
