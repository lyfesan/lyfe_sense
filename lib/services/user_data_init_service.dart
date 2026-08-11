import 'package:appwrite/models.dart' as appwrite_models;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/account_repository.dart';
import '../repositories/category_repository.dart';
import '../repositories/auth_repository.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../core/constants/predefined_data.dart';

class UserDataInitService {
  final Ref _ref;

  UserDataInitService(this._ref);

  /// Initializes default data for a user.
  /// If [user] is provided, it uses that user. Otherwise, it reads from [authViewModelProvider].
  Future<void> initializeUserData([appwrite_models.User? user]) async {
    final currentUser = user ?? _ref.read(authViewModelProvider).value;
    if (currentUser == null) return;

    final userId = currentUser.$id;
    final authRepo = _ref.read(authRepositoryProvider);
    final accountRepo = _ref.read(accountRepositoryProvider);
    final categoryRepo = _ref.read(categoryRepositoryProvider);

    // 1. Initialize User Profile if missing
    final profile = await authRepo.getAppProfile(userId);
    if (profile == null) {
      print('Profile document missing for $userId. Creating now...');
      try {
        await authRepo.createAppProfile(userId, {
          'name': currentUser.name,
          'email': currentUser.email,
          'photo': null,
        });
        print('Profile document created successfully.');
      } catch (e) {
        print('Failed to create profile document: $e');
      }
    }

    // 2. Initialize Accounts if none exist
    final accounts = await accountRepo.getUserAccounts(userId);
    if (accounts.isEmpty) {
      print('Initializing default accounts for $userId...');
      for (final accountName in PredefinedData.financeAccount) {
        await accountRepo.addAccount(userId, accountName);
      }
    }

    // 3. Initialize Expense Categories if none exist
    final expenseCategories = await categoryRepo.getCategories(userId, 'expense');
    if (expenseCategories.isEmpty) {
      print('Initializing default expense categories for $userId...');
      for (final cat in PredefinedData.expenseCategories) {
        await categoryRepo.addCategory(
          userId,
          cat['name']!,
          cat['icon']!,
          'expense',
        );
      }
    }

    // 4. Initialize Income Categories if none exist
    final incomeCategories = await categoryRepo.getCategories(userId, 'income');
    if (incomeCategories.isEmpty) {
      print('Initializing default income categories for $userId...');
      for (final cat in PredefinedData.incomeCategories) {
        await categoryRepo.addCategory(
          userId,
          cat['name']!,
          cat['icon']!,
          'income',
        );
      }
    }
  }
}

final userDataInitServiceProvider = Provider<UserDataInitService>((ref) {
  return UserDataInitService(ref);
});
