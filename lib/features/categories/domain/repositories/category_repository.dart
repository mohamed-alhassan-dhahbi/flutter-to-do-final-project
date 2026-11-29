import 'package:dartz/dartz.dart';
import 'package:todo_app_2026/core/failures/failures.dart';
import 'package:todo_app_2026/features/categories/domain/entities/category_entity.dart';

abstract class CategoryRepository {
  Future<Either<Failure, List<CategoryEntity>>> getCategories();

  Future<Either<Failure, Unit>> addCategory(CategoryEntity category);

  // Sert à renommer et à recolorer
  Future<Either<Failure, Unit>> updateCategory(CategoryEntity category);

  // Retire aussi la catégorie des tâches qui l'utilisent
  Future<Either<Failure, Unit>> deleteCategory(String id);
}
