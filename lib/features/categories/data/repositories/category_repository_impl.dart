import 'package:dartz/dartz.dart';
import 'package:todo_app_2026/core/failures/category_failures.dart';
import 'package:todo_app_2026/core/failures/failures.dart';
import 'package:todo_app_2026/core/network/network_info.dart';
import 'package:todo_app_2026/features/categories/data/datasources/category_data_source.dart';
import 'package:todo_app_2026/features/categories/data/models/category_model.dart';
import 'package:todo_app_2026/features/categories/domain/entities/category_entity.dart';
import 'package:todo_app_2026/features/categories/domain/repositories/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryDataSource dataSource;
  final NetwortkInfo networkInfo;

  CategoryRepositoryImpl({
    required this.dataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories() async {
    if (await networkInfo.isConnected) {
      try {
        final categories = await dataSource.getCategories();
        return Right(categories);
      } catch (_) {
        return Left(GetCategoriesFailure());
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> addCategory(CategoryEntity category) async {
    if (await networkInfo.isConnected) {
      try {
        await dataSource.addCategory(CategoryModel.fromEntity(category));
        return const Right(unit);
      } catch (_) {
        return Left(AddCategoryFailure());
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> updateCategory(
    CategoryEntity category,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        await dataSource.updateCategory(CategoryModel.fromEntity(category));
        return const Right(unit);
      } catch (_) {
        return Left(UpdateCategoryFailure());
      }
    } else {
      return Left(OfflineFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteCategory(String id) async {
    if (await networkInfo.isConnected) {
      try {
        await dataSource.deleteCategory(id);
        return const Right(unit);
      } catch (_) {
        return Left(DeleteCategoryFailure());
      }
    } else {
      return Left(OfflineFailure());
    }
  }
}
