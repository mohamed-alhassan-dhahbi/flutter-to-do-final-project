import 'package:flutter/material.dart';
import 'package:todo_app_2026/core/strings/task_strings.dart';
import 'package:todo_app_2026/features/categories/domain/entities/category_entity.dart';

/// Formulaire partagé par l'écran d'ajout et l'écran de modification.
class TaskForm extends StatefulWidget {
  final String initialTitle;
  final String initialDescription;
  final String submitLabel;
  final bool isLoading;
  final List<CategoryEntity> categories;
  final String? initialCategoryId;
  final void Function(String title, String? description, String? categoryId)
  onSubmit;

  const TaskForm({
    super.key,
    this.initialTitle = '',
    this.initialDescription = '',
    required this.submitLabel,
    required this.isLoading,
    this.categories = const [],
    this.initialCategoryId,
    required this.onSubmit,
  });

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  String? _categoryId;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.initialCategoryId;
    _titleController = TextEditingController(text: widget.initialTitle);
    _descriptionController = TextEditingController(
      text: widget.initialDescription,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final description = _descriptionController.text.trim();
    widget.onSubmit(
      _titleController.text.trim(),
      description.isEmpty ? null : description,
      _categoryId,
    );
  }

  Widget _buildCategoryPicker() {
    // Si la catégorie de la tâche n'existe plus, on n'affiche rien de sélectionné.
    final exists = widget.categories.any((c) => c.id == _categoryId);
    return DropdownButtonFormField<String?>(
      key: ValueKey('${widget.categories.length}-$exists'),
      initialValue: exists ? _categoryId : null,
      isExpanded: true,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        labelText: TASK_CATEGORY_LABEL,
      ),
      items: [
        const DropdownMenuItem<String?>(
          value: null,
          child: Text(TASK_NO_CATEGORY),
        ),
        for (final category in widget.categories)
          DropdownMenuItem<String?>(
            value: category.id,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 8,
                  backgroundColor: Color(category.colorValue),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(category.name, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
      ],
      onChanged: widget.isLoading
          ? null
          : (value) => setState(() => _categoryId = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return TASK_TITLE_REQUIRED;
                }
                return null;
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: TASK_TITLE_LABEL,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: TASK_DESCRIPTION_LABEL,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            _buildCategoryPicker(),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: widget.isLoading ? null : _submit,
                child: widget.isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(widget.submitLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
