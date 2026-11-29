import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app_2026/core/utils/snack_bar_message.dart';
import 'package:todo_app_2026/core/widgets/loading_widget.dart';
import 'package:todo_app_2026/features/categories/domain/entities/category_entity.dart';
import 'package:todo_app_2026/features/categories/presentation/blocs/categories/categories_bloc.dart';
import 'package:todo_app_2026/features/categories/presentation/widgets/category_form_dialog.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  @override
  void initState() {
    super.initState();
    // Recharge la liste à chaque ouverture de l'onglet.
    context.read<CategoriesBloc>().add(LoadCategoriesEvent());
  }

  Future<void> _confirmDelete(CategoryEntity category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer la catégorie'),
        content: Text(
          'Supprimer « ${category.name} » ? Les tâches de cette catégorie '
          'seront conservées, mais sans catégorie.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<CategoriesBloc>().add(DeleteCategoryEvent(category.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<CategoriesBloc, CategoriesState>(
        listenWhen: (previous, current) =>
            current is CategoriesLoaded && current.message != null,
        listener: (context, state) {
          if (state is CategoriesLoaded && state.message != null) {
            final snackBar = SnackBarMessage();
            if (state.isError) {
              snackBar.showErrorSnackBar(
                message: state.message!,
                context: context,
              );
            } else {
              snackBar.showSuccessSnackBar(
                message: state.message!,
                context: context,
              );
            }
          }
        },
        builder: (context, state) {
          if (state is CategoriesError) {
            return _ErrorView(
              message: state.message,
              onRetry: () => context.read<CategoriesBloc>().add(
                LoadCategoriesEvent(),
              ),
            );
          }
          if (state is CategoriesLoaded) {
            if (state.categories.isEmpty) {
              return const Center(
                child: Text('Aucune catégorie. Appuyez sur + pour en ajouter.'),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
              itemCount: state.categories.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final category = state.categories[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Color(category.colorValue),
                  ),
                  title: Text(category.name),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Modifier',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => showCategoryFormDialog(
                          context,
                          category: category,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Supprimer',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirmDelete(category),
                      ),
                    ],
                  ),
                );
              },
            );
          }
          return const LoadingWidget();
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Ajouter une catégorie',
        onPressed: () => showCategoryFormDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onRetry,
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }
}
