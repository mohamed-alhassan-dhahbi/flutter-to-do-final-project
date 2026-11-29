import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app_2026/core/failures/category_failures.dart';
import 'package:todo_app_2026/core/failures/failures.dart';
import 'package:todo_app_2026/core/strings/category_messages.dart';
import 'package:todo_app_2026/core/strings/failures.dart';
import 'package:todo_app_2026/features/categories/domain/entities/category_entity.dart';
import 'package:todo_app_2026/features/categories/domain/usecases/add_category.dart';
import 'package:todo_app_2026/features/categories/domain/usecases/delete_category.dart';
import 'package:todo_app_2026/features/categories/domain/usecases/get_categories.dart';
import 'package:todo_app_2026/features/categories/domain/usecases/update_category.dart';

part 'categories_event.dart';
part 'categories_state.dart';

class CategoriesBloc extends Bloc<CategoriesEvent, CategoriesState> {
  final GetCategories getCategories;
  final AddCategory addCategory;
  final UpdateCategory updateCategory;
  final DeleteCategory deleteCategory;

  CategoriesBloc({
    required this.getCategories,
    required this.addCategory,
    required this.updateCategory,
    required this.deleteCategory,
  }) : super(CategoriesInitial()) {
    on<LoadCategoriesEvent>(_onLoad);
    on<AddCategoryEvent>(_onAdd);
    on<UpdateCategoryEvent>(_onUpdate);
    on<DeleteCategoryEvent>(_onDelete);
  }

  List<CategoryEntity> get _currentCategories {
    final current = state;
    return current is CategoriesLoaded ? current.categories : const [];
  }

  Future<void> _onLoad(
    LoadCategoriesEvent event,
    Emitter<CategoriesState> emit,
  ) async {
    emit(CategoriesLoading());
    final result = await getCategories();
    result.fold(
      (failure) => emit(CategoriesError(message: _mapFailure(failure))),
      (categories) => emit(CategoriesLoaded(categories: categories)),
    );
  }

  Future<void> _onAdd(
    AddCategoryEvent event,
    Emitter<CategoriesState> emit,
  ) async {
    final result = await addCategory(
      CategoryEntity(
        id: '', // l'identifiant réel est généré par Firestore
        name: event.name,
        colorValue: event.colorValue,
        createdAt: DateTime.now(),
      ),
    );
    await _handleResult(result, emit, CATEGORY_ADD_SUCCESS_MESSAGE);
  }

  Future<void> _onUpdate(
    UpdateCategoryEvent event,
    Emitter<CategoriesState> emit,
  ) async {
    final result = await updateCategory(event.category);
    await _handleResult(result, emit, CATEGORY_UPDATE_SUCCESS_MESSAGE);
  }

  Future<void> _onDelete(
    DeleteCategoryEvent event,
    Emitter<CategoriesState> emit,
  ) async {
    final result = await deleteCategory(event.id);
    await _handleResult(result, emit, CATEGORY_DELETE_SUCCESS_MESSAGE);
  }

  /// Traite le résultat d'une opération (ajout, modification, suppression) :
  /// - échec  -> on garde la liste actuelle et on affiche l'erreur ;
  /// - succès -> on recharge la liste et on affiche le message de succès.
  Future<void> _handleResult(
    Either<Failure, Unit> result,
    Emitter<CategoriesState> emit,
    String successMessage,
  ) async {
    final previous = _currentCategories;

    if (result.isLeft()) {
      final failure = result.swap().getOrElse(() => ServerFailure());
      emit(
        CategoriesLoaded(
          categories: previous,
          message: _mapFailure(failure),
          isError: true,
        ),
      );
      return;
    }

    final reload = await getCategories();
    reload.fold(
      (failure) => emit(CategoriesError(message: _mapFailure(failure))),
      (categories) => emit(
        CategoriesLoaded(categories: categories, message: successMessage),
      ),
    );
  }

  String _mapFailure(Failure failure) {
    if (failure is OfflineFailure) return OFFLINE_FAILURE_MESSAGE;
    if (failure is GetCategoriesFailure) return CATEGORY_GET_FAILURE_MESSAGE;
    if (failure is AddCategoryFailure) return CATEGORY_ADD_FAILURE_MESSAGE;
    if (failure is UpdateCategoryFailure) {
      return CATEGORY_UPDATE_FAILURE_MESSAGE;
    }
    if (failure is DeleteCategoryFailure) {
      return CATEGORY_DELETE_FAILURE_MESSAGE;
    }
    return SERVER_FAILURE_MESSAGE;
  }
}

/// Liste des catégories de l'état courant (vide tant qu'elles ne sont pas chargées).
/// Utilisée par les écrans de tâches (sélecteur et étiquette de catégorie).
List<CategoryEntity> categoriesFromState(CategoriesState state) =>
    state is CategoriesLoaded ? state.categories : const <CategoryEntity>[];
