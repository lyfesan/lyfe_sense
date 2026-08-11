import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category.dart';
import '../repositories/category_repository.dart';
import 'auth_viewmodel.dart';

class CategoryState {
  final List<CategoryModel> expenseCategories;
  final List<CategoryModel> incomeCategories;

  CategoryState({
    required this.expenseCategories,
    required this.incomeCategories,
  });
}

class CategoryViewModel extends AsyncNotifier<CategoryState> {
  @override
  FutureOr<CategoryState> build() async {
    final user = ref.watch(authViewModelProvider).value;
    if (user == null) {
      return CategoryState(expenseCategories: [], incomeCategories: []);
    }
    final repo = ref.watch(categoryRepositoryProvider);
    final expenses = await repo.getCategories(user.$id, 'expense');
    final incomes = await repo.getCategories(user.$id, 'income');
    return CategoryState(expenseCategories: expenses, incomeCategories: incomes);
  }

  Future<void> refresh() async {
    final user = ref.read(authViewModelProvider).value;
    if (user == null) return;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(categoryRepositoryProvider);
      final expenses = await repo.getCategories(user.$id, 'expense');
      final incomes = await repo.getCategories(user.$id, 'income');
      return CategoryState(expenseCategories: expenses, incomeCategories: incomes);
    });
  }

  Future<void> addCategory({
    required String name,
    required String icon,
    required String type, // 'expense' or 'income'
  }) async {
    final user = ref.read(authViewModelProvider).value;
    if (user == null) return;

    final repo = ref.read(categoryRepositoryProvider);
    await repo.addCategory(user.$id, name, icon, type);
    await refresh();
  }

  Future<void> updateCategory({
    required String categoryId,
    required String name,
    required String icon,
  }) async {
    final repo = ref.read(categoryRepositoryProvider);
    await repo.updateCategory(categoryId, name, icon);
    await refresh();
  }

  Future<void> deleteCategory(String categoryId) async {
    final repo = ref.read(categoryRepositoryProvider);
    await repo.deleteCategory(categoryId);
    await refresh();
  }
}

final categoryViewModelProvider =
    AsyncNotifierProvider<CategoryViewModel, CategoryState>(() {
  return CategoryViewModel();
});
