import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:todo_app_2026/core/exceptions/exceptions.dart';
import 'package:todo_app_2026/core/firebase/auth_service.dart';
import 'package:todo_app_2026/features/categories/data/models/category_model.dart';

abstract class CategoryDataSource {
  Future<List<CategoryModel>> getCategories();
  Future<void> addCategory(CategoryModel category);
  Future<void> updateCategory(CategoryModel category);
  Future<void> deleteCategory(String id);
}

class CategoryDataSourceImpl implements CategoryDataSource {
  final FirebaseFirestore firestore;
  final AuthService authService;

  CategoryDataSourceImpl({
    required this.firestore,
    required this.authService,
  });

  String get _uid {
    final user = authService.currentUser;
    if (user == null) throw ServerException();
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _categories =>
      firestore.collection('users').doc(_uid).collection('categories');

  CollectionReference<Map<String, dynamic>> get _tasks =>
      firestore.collection('users').doc(_uid).collection('tasks');

  @override
  Future<List<CategoryModel>> getCategories() async {
    final snapshot = await _categories.orderBy('createdAt').get();
    return snapshot.docs.map(CategoryModel.fromFirestore).toList();
  }

  @override
  Future<void> addCategory(CategoryModel category) async {
    final ref = _categories.doc(); // génère un nouvel identifiant
    final data = category.toFirestore();
    data['id'] = ref.id;
    await ref.set(data);
  }

  @override
  Future<void> updateCategory(CategoryModel category) async {
    await _categories.doc(category.id).update({
      'name': category.name,
      'colorValue': category.colorValue,
    });
  }

  @override
  Future<void> deleteCategory(String id) async {
    final tasksUsingCategory =
        await _tasks.where('categoryId', isEqualTo: id).get();

    final batch = firestore.batch();
    for (final doc in tasksUsingCategory.docs) {
      batch.update(doc.reference, {'categoryId': null});
    }
    batch.delete(_categories.doc(id));
    await batch.commit();
  }
}
