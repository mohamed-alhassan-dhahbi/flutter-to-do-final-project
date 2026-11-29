part of 'categories_bloc.dart';

abstract class CategoriesState extends Equatable {
  const CategoriesState();

  @override
  List<Object?> get props => [];
}

class CategoriesInitial extends CategoriesState {}

/// Chargement de la liste en cours.
class CategoriesLoading extends CategoriesState {}

/// Liste chargée. [message] est un retour à afficher dans un SnackBar
/// après une opération (succès ou erreur selon [isError]).
class CategoriesLoaded extends CategoriesState {
  final List<CategoryEntity> categories;
  final String? message;
  final bool isError;
  // Garantit qu'un même message répété (ex. "hors ligne" deux fois de suite)
  // produit bien un nouvel état et donc un nouveau SnackBar.
  final int _stamp;

  CategoriesLoaded({
    required this.categories,
    this.message,
    this.isError = false,
  }) : _stamp = message == null ? 0 : DateTime.now().microsecondsSinceEpoch;

  @override
  List<Object?> get props => [categories, message, isError, _stamp];
}

/// Le chargement de la liste a échoué.
class CategoriesError extends CategoriesState {
  final String message;

  const CategoriesError({required this.message});

  @override
  List<Object?> get props => [message];
}
