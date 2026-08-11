import 'package:appwrite/appwrite.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/config/appwrite_config.dart';
import '../core/network/appwrite_client.dart';
import '../models/income.dart';

abstract class IncomeRepository {
  Future<List<Income>> getUserIncomes(String userId);
  Future<Income> addIncome(Income income);
  Future<void> updateIncome(Income income);
  Future<void> deleteIncome(String incomeId);
}

class AppwriteIncomeRepository implements IncomeRepository {
  final Databases _databases;

  AppwriteIncomeRepository({required Databases databases})
      : _databases = databases;

  @override
  Future<List<Income>> getUserIncomes(String userId) async {
    try {
      final response = await _databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.incomesCollectionId,
        queries: [
          Query.equal('userId', userId),
          Query.orderDesc('date'),
        ],
      );

      return response.documents
          .map((doc) => Income.fromMap(doc.data, documentId: doc.$id))
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<Income> addIncome(Income income) async {
    final response = await _databases.createDocument(
      databaseId: AppwriteConfig.databaseId,
      collectionId: AppwriteConfig.incomesCollectionId,
      documentId: ID.unique(),
      data: income.toMap(),
    );

    return Income.fromMap(response.data, documentId: response.$id);
  }

  @override
  Future<void> updateIncome(Income income) async {
    await _databases.updateDocument(
      databaseId: AppwriteConfig.databaseId,
      collectionId: AppwriteConfig.incomesCollectionId,
      documentId: income.id,
      data: income.toMap(),
    );
  }

  @override
  Future<void> deleteIncome(String incomeId) async {
    await _databases.deleteDocument(
      databaseId: AppwriteConfig.databaseId,
      collectionId: AppwriteConfig.incomesCollectionId,
      documentId: incomeId,
    );
  }
}

// Riverpod Provider
final incomeRepositoryProvider = Provider<IncomeRepository>((ref) {
  return AppwriteIncomeRepository(
    databases: ref.watch(appwriteDatabasesProvider),
  );
});
