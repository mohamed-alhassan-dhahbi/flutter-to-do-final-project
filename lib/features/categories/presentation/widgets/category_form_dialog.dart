import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app_2026/features/categories/domain/entities/category_entity.dart';
import 'package:todo_app_2026/features/categories/presentation/blocs/categories/categories_bloc.dart';

/// Palette de couleurs proposées (valeurs ARGB).
const List<int> kCategoryColors = [
  0xFFE53935, // rouge
  0xFFD81B60, // rose
  0xFF8E24AA, // violet
  0xFF5E35B1, // violet foncé
  0xFF3949AB, // indigo
  0xFF1E88E5, // bleu
  0xFF00897B, // turquoise
  0xFF43A047, // vert
  0xFFC0CA33, // citron
  0xFFFB8C00, // orange
  0xFF6D4C41, // marron
  0xFF546E7A, // gris-bleu
];

/// Ouvre la boîte de dialogue d'ajout (category == null)
/// ou de modification (category != null).
Future<void> showCategoryFormDialog(
  BuildContext context, {
  CategoryEntity? category,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => CategoryFormDialog(category: category),
  );
}

class CategoryFormDialog extends StatefulWidget {
  final CategoryEntity? category;

  const CategoryFormDialog({super.key, this.category});

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late int _selectedColor;
  late final List<int> _colors;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.category?.name ?? '',
    );
    _selectedColor = widget.category?.colorValue ?? kCategoryColors.first;
    // Si la couleur actuelle n'est pas dans la palette, on l'ajoute en tête.
    _colors = kCategoryColors.contains(_selectedColor)
        ? kCategoryColors
        : [_selectedColor, ...kCategoryColors];
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final bloc = context.read<CategoriesBloc>();

    if (_isEditing) {
      bloc.add(
        UpdateCategoryEvent(
          CategoryEntity(
            id: widget.category!.id,
            name: name,
            colorValue: _selectedColor,
            createdAt: widget.category!.createdAt,
          ),
        ),
      );
    } else {
      bloc.add(AddCategoryEvent(name: name, colorValue: _selectedColor));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        _isEditing ? 'Modifier la catégorie' : 'Nouvelle catégorie',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                maxLength: 30,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Nom'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Le nom est obligatoire';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              const Text('Couleur'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _colors.map(_buildColorDot).toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_isEditing ? 'Enregistrer' : 'Ajouter'),
        ),
      ],
    );
  }

  Widget _buildColorDot(int colorValue) {
    final isSelected = colorValue == _selectedColor;
    return GestureDetector(
      onTap: () => setState(() => _selectedColor = colorValue),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Color(colorValue),
          shape: BoxShape.circle,
          border: isSelected
              ? Border.all(
                  color: Theme.of(context).colorScheme.onSurface,
                  width: 3,
                )
              : null,
        ),
        child: isSelected
            ? const Icon(Icons.check, color: Colors.white, size: 20)
            : null,
      ),
    );
  }
}
