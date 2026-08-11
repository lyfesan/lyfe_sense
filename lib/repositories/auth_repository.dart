import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as appwrite_models;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/config/appwrite_config.dart';
import '../core/network/appwrite_client.dart';
import '../models/app_user.dart';

abstract class AuthRepository {
  Future<appwrite_models.User?> getCurrentUser();
  Future<appwrite_models.Session?> signIn({required String email, required String password});
  Future<appwrite_models.User?> signUp({
    required String email,
    required String password,
    required String name,
  });
  Future<void> signOut();
  Future<AppUser?> getAppProfile(String userId);
  Future<void> createAppProfile(String userId, Map<String, dynamic> data);
  Future<void> updateAppProfile(String userId, Map<String, dynamic> data);
  Future<void> sendPasswordReset(String email);
  Future<void> updateEmail(String newEmail, String currentPassword);
  Future<void> updateName(String name);
}

class AppwriteAuthRepository implements AuthRepository {
  final Account _account;
  final Databases _databases;

  AppwriteAuthRepository({
    required Account account,
    required Databases databases,
  })  : _account = account,
        _databases = databases;

  @override
  Future<appwrite_models.User?> getCurrentUser() async {
    try {
      return await _account.get();
    } catch (e) {
      return null;
    }
  }

  @override
  Future<appwrite_models.Session?> signIn({
    required String email,
    required String password,
  }) async {
    return await _account.createEmailPasswordSession(
      email: email,
      password: password,
    );
  }

  @override
  Future<appwrite_models.User?> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    final user = await _account.create(
      userId: ID.unique(),
      email: email,
      password: password,
      name: name,
    );

    // Auto sign in after sign up to establish session
    await signIn(email: email, password: password);

    // Create user profile document in Appwrite database
    try {
      await _databases.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.usersCollectionId,
        documentId: user.$id,
        data: {
          'name': name,
          'email': email,
          'photo': null,
        },
      );
    } catch (_) {
      // Document creation can be retried if database is not yet ready
    }

    return user;
  }

  @override
  Future<void> signOut() async {
    await _account.deleteSession(sessionId: 'current');
  }

  @override
  Future<AppUser?> getAppProfile(String userId) async {
    try {
      final doc = await _databases.getDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.usersCollectionId,
        documentId: userId,
      );
      return AppUser.fromMap(doc.data, documentId: doc.$id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> createAppProfile(String userId, Map<String, dynamic> data) async {
    await _databases.createDocument(
      databaseId: AppwriteConfig.databaseId,
      collectionId: AppwriteConfig.usersCollectionId,
      documentId: userId,
      data: data,
    );
  }

  @override
  Future<void> updateAppProfile(String userId, Map<String, dynamic> data) async {
    final updateData = {
      ...data,
    };
    await _databases.updateDocument(
      databaseId: AppwriteConfig.databaseId,
      collectionId: AppwriteConfig.usersCollectionId,
      documentId: userId,
      data: updateData,
    );
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await _account.createRecovery(
      email: email,
      url: 'https://cloud.appwrite.io/v1/recovery', // Replace with app deep link if needed
    );
  }

  @override
  Future<void> updateEmail(String newEmail, String currentPassword) async {
    await _account.updateEmail(
      email: newEmail,
      password: currentPassword,
    );
  }

  @override
  Future<void> updateName(String name) async {
    await _account.updateName(name: name);
  }
}

// Riverpod Provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AppwriteAuthRepository(
    account: ref.watch(appwriteAccountProvider),
    databases: ref.watch(appwriteDatabasesProvider),
  );
});
