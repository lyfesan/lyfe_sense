import 'package:appwrite/appwrite.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/config/appwrite_config.dart';
import '../core/network/appwrite_client.dart';
import '../models/category.dart';

abstract class CategoryRepository {
  Future<List<CategoryModel>> getCategories(String userId, String type); // type: 'expense' or 'income'
  Future<CategoryModel> addCategory(String userId, String name, String icon, String type);
  Future<void> updateCategory(String categoryId, String name, String icon);
  Future<void> deleteCategory(String categoryId);
}

class AppwriteCategoryRepository implements CategoryRepository {
  final Databases _databases;

  AppwriteCategoryRepository({required Databases databases})
      : _databases = databases;

  @override
  Future<List<CategoryModel>> getCategories(String userId, String type) async {
    try {
      final response = await _databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.categoriesCollectionId,
        queries: [
          Query.equal('userId', userId),
          Query.equal('type', type),
          Query.orderAsc('name'),
        ],
      );

      return response.documents
          .map((doc) => CategoryModel.fromMap(doc.data, documentId: doc.$id))
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<CategoryModel> addCategory(
    String userId,
    String name,
    String icon,
    String type,
  ) async {
    final response = await _databases.createDocument(
      databaseId: AppwriteConfig.databaseId,
      collectionId: AppwriteConfig.categoriesCollectionId,
      documentId: ID.unique(),
      data: {
        'userId': userId,
        'name': name,
        'icon': icon,
        'type': type,
      },
    );

    return CategoryModel.fromMap(response.data, documentId: response.$id);
  }

  @override
  Future<void> updateCategory(String categoryId, String name, String icon) async {
    await _databases.updateDocument(
      databaseId: AppwriteConfig.databaseId,
      collectionId: AppwriteConfig.categoriesCollectionId,
      documentId: categoryId,
      data: {
        'name': name,
        'icon': icon,
      },
    );
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    await _databases.deleteDocument(
      databaseId: AppwriteConfig.databaseId,
      collectionId: AppwriteConfig.categoriesCollectionId,
      documentId: categoryId,
    );
  }
}

// Riverpod Provider
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return AppwriteCategoryRepository(
    databases: ref.watch(appwriteDatabasesProvider),
  );
});
