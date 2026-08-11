import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/expense.dart';
import '../repositories/expense_repository.dart';
import 'auth_viewmodel.dart';

class ExpenseViewModel extends AsyncNotifier<List<Expense>> {
  @override
  FutureOr<List<Expense>> build() async {
    final user = ref.watch(authViewModelProvider).value;
    if (user == null) return [];
    final repo = ref.watch(expenseRepositoryProvider);
    return await repo.getUserExpenses(user.$id);
  }

  Future<void> refresh() async {
    final user = ref.read(authViewModelProvider).value;
    if (user == null) return;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(expenseRepositoryProvider);
      return await repo.getUserExpenses(user.$id);
    });
  }

  Future<void> addExpense({
    required String name,
    required double amount,
    required String accountId,
    required String categoryId,
    required DateTime date,
  }) async {
    final user = ref.read(authViewModelProvider).value;
    if (user == null) return;

    final newExpense = Expense(
      id: '',
      name: name,
      amount: amount,
      accountId: accountId,
      categoryId: categoryId,
      date: date,
      userId: user.$id,
    );

    final repo = ref.read(expenseRepositoryProvider);
    await repo.addExpense(newExpense);
    await refresh();
  }

  Future<void> updateExpense(Expense expense) async {
    final repo = ref.read(expenseRepositoryProvider);
    await repo.updateExpense(expense);
    await refresh();
  }

  Future<void> deleteExpense(String expenseId) async {
    final repo = ref.read(expenseRepositoryProvider);
    await repo.deleteExpense(expenseId);
    await refresh();
  }
}

// Riverpod Provider
final expenseViewModelProvider =
    AsyncNotifierProvider<ExpenseViewModel, List<Expense>>(() {
  return ExpenseViewModel();
});
