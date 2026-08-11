import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/income.dart';
import '../repositories/income_repository.dart';
import 'auth_viewmodel.dart';

class IncomeViewModel extends AsyncNotifier<List<Income>> {
  @override
  FutureOr<List<Income>> build() async {
    final user = ref.watch(authViewModelProvider).value;
    if (user == null) return [];
    final repo = ref.watch(incomeRepositoryProvider);
    return await repo.getUserIncomes(user.$id);
  }

  Future<void> refresh() async {
    final user = ref.read(authViewModelProvider).value;
    if (user == null) return;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(incomeRepositoryProvider);
      return await repo.getUserIncomes(user.$id);
    });
  }

  Future<void> addIncome({
    required String name,
    required double amount,
    required String accountId,
    required String categoryId,
    required DateTime date,
  }) async {
    final user = ref.read(authViewModelProvider).value;
    if (user == null) return;

    final newIncome = Income(
      id: '',
      name: name,
      amount: amount,
      accountId: accountId,
      categoryId: categoryId,
      date: date,
      userId: user.$id,
    );

    final repo = ref.read(incomeRepositoryProvider);
    await repo.addIncome(newIncome);
    await refresh();
  }

  Future<void> updateIncome(Income income) async {
    final repo = ref.read(incomeRepositoryProvider);
    await repo.updateIncome(income);
    await refresh();
  }

  Future<void> deleteIncome(String incomeId) async {
    final repo = ref.read(incomeRepositoryProvider);
    await repo.deleteIncome(incomeId);
    await refresh();
  }
}

// Riverpod Provider
final incomeViewModelProvider =
    AsyncNotifierProvider<IncomeViewModel, List<Income>>(() {
  return IncomeViewModel();
});
