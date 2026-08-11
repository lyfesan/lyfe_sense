import 'package:appwrite/appwrite.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/config/appwrite_config.dart';
import '../core/network/appwrite_client.dart';
import '../models/expense.dart';

abstract class ExpenseRepository {
  Future<List<Expense>> getUserExpenses(String userId);
  Future<Expense> addExpense(Expense expense);
  Future<void> updateExpense(Expense expense);
  Future<void> deleteExpense(String expenseId);
}

class AppwriteExpenseRepository implements ExpenseRepository {
  final Databases _databases;

  AppwriteExpenseRepository({required Databases databases})
      : _databases = databases;

  @override
  Future<List<Expense>> getUserExpenses(String userId) async {
    try {
      final response = await _databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.expensesCollectionId,
        queries: [
          Query.equal('userId', userId),
          Query.orderDesc('date'),
        ],
      );

      return response.documents
          .map((doc) => Expense.fromMap(doc.data, documentId: doc.$id))
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<Expense> addExpense(Expense expense) async {
    final response = await _databases.createDocument(
      databaseId: AppwriteConfig.databaseId,
      collectionId: AppwriteConfig.expensesCollectionId,
      documentId: ID.unique(),
      data: expense.toMap(),
    );

    return Expense.fromMap(response.data, documentId: response.$id);
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    await _databases.updateDocument(
      databaseId: AppwriteConfig.databaseId,
      collectionId: AppwriteConfig.expensesCollectionId,
      documentId: expense.id,
      data: expense.toMap(),
    );
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    await _databases.deleteDocument(
      databaseId: AppwriteConfig.databaseId,
      collectionId: AppwriteConfig.expensesCollectionId,
      documentId: expenseId,
    );
  }
}

// Riverpod Provider
final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return AppwriteExpenseRepository(
    databases: ref.watch(appwriteDatabasesProvider),
  );
});
