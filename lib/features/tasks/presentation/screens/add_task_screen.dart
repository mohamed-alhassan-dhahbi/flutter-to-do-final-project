import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app_2026/core/strings/task_strings.dart';
import 'package:todo_app_2026/core/utils/snack_bar_message.dart';
import 'package:todo_app_2026/features/categories/domain/entities/category_entity.dart';
import 'package:todo_app_2026/features/categories/presentation/blocs/categories/categories_bloc.dart';
import 'package:todo_app_2026/features/tasks/domain/entities/task_entity.dart';
import 'package:todo_app_2026/features/tasks/presentation/blocs/tasks/tasks_bloc.dart';
import 'package:todo_app_2026/features/tasks/presentation/widgets/task_form.dart';
import 'package:todo_app_2026/features/tasks/presentation/widgets/task_screen_header.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  @override
  void initState() {
    super.initState();
    // Charge les catégories pour le sélecteur.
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
            message: state.message ?? TASK_ADD_SUCCESS,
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
            const TaskScreenHeader(title: TASK_ADD_TITLE),
            BlocBuilder<TasksBloc, TasksState>(
              buildWhen: (previous, current) =>
                  previous.actionStatus != current.actionStatus,
              builder: (context, state) {
                return TaskForm(
                  submitLabel: TASK_ADD_BUTTON,
                  isLoading: state.actionStatus == TaskActionStatus.inProgress,
                  categories: context.select<CategoriesBloc, List<CategoryEntity>>(
                    (bloc) => categoriesFromState(bloc.state),
                  ),
                  onSubmit: (title, description, categoryId) {
                    // id vide : Firestore génère l'id réel à l'ajout.
                    final task = TaskEntity(
                      id: '',
                      title: title,
                      description: description,
                      categoryId: categoryId,
                      createdAt: DateTime.now(),
                    );
                    context.read<TasksBloc>().add(AddTaskEvent(task));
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
