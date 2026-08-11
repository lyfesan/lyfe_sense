import 'package:appwrite/appwrite.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/config/appwrite_config.dart';
import '../core/network/appwrite_client.dart';
import '../models/account.dart';

abstract class AccountRepository {
  Future<List<AccountModel>> getUserAccounts(String userId);
  Future<AccountModel> addAccount(String userId, String name);
  Future<void> updateAccount(String accountId, String name);
  Future<void> deleteAccount(String accountId);
}

class AppwriteAccountRepository implements AccountRepository {
  final Databases _databases;

  AppwriteAccountRepository({required Databases databases})
      : _databases = databases;

  @override
  Future<List<AccountModel>> getUserAccounts(String userId) async {
    try {
      final response = await _databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.accountsCollectionId,
        queries: [
          Query.equal('userId', userId),
          Query.orderAsc('name'),
        ],
      );

      return response.documents
          .map((doc) => AccountModel.fromMap(doc.data, documentId: doc.$id))
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<AccountModel> addAccount(String userId, String name) async {
    final response = await _databases.createDocument(
      databaseId: AppwriteConfig.databaseId,
      collectionId: AppwriteConfig.accountsCollectionId,
      documentId: ID.unique(),
      data: {
        'userId': userId,
        'name': name,
      },
    );

    return AccountModel.fromMap(response.data, documentId: response.$id);
  }

  @override
  Future<void> updateAccount(String accountId, String name) async {
    await _databases.updateDocument(
      databaseId: AppwriteConfig.databaseId,
      collectionId: AppwriteConfig.accountsCollectionId,
      documentId: accountId,
      data: {
        'name': name,
      },
    );
  }

  @override
  Future<void> deleteAccount(String accountId) async {
    await _databases.deleteDocument(
      databaseId: AppwriteConfig.databaseId,
      collectionId: AppwriteConfig.accountsCollectionId,
      documentId: accountId,
    );
  }
}

// Riverpod Provider
final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AppwriteAccountRepository(
    databases: ref.watch(appwriteDatabasesProvider),
  );
});
