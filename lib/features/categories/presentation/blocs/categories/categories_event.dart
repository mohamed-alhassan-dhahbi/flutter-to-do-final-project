part of 'categories_bloc.dart';

abstract class CategoriesEvent extends Equatable {
  const CategoriesEvent();

  @override
  List<Object?> get props => [];
}

/// Charger (ou recharger) la liste des catégories.
class LoadCategoriesEvent extends CategoriesEvent {}

/// Ajouter une catégorie (nom + couleur).
class AddCategoryEvent extends CategoriesEvent {
  final String name;
  final int colorValue;

  const AddCategoryEvent({required this.name, required this.colorValue});

  @override
  List<Object?> get props => [name, colorValue];
}

/// Renommer et/ou recolorer une catégorie existante.
class UpdateCategoryEvent extends CategoriesEvent {
  final CategoryEntity category;

  const UpdateCategoryEvent(this.category);

  @override
  List<Object?> get props => [category];
}

/// Supprimer une catégorie (les tâches sont conservées, sans catégorie).
class DeleteCategoryEvent extends CategoriesEvent {
  final String id;

  const DeleteCategoryEvent(this.id);

  @override
  List<Object?> get props => [id];
}
