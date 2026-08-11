import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/account.dart';
import '../repositories/account_repository.dart';
import 'auth_viewmodel.dart';

class AccountViewModel extends AsyncNotifier<List<AccountModel>> {
  @override
  FutureOr<List<AccountModel>> build() async {
    final user = ref.watch(authViewModelProvider).value;
    if (user == null) return [];
    final repo = ref.watch(accountRepositoryProvider);
    return await repo.getUserAccounts(user.$id);
  }

  Future<void> refresh() async {
    final user = ref.read(authViewModelProvider).value;
    if (user == null) return;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(accountRepositoryProvider);
      return await repo.getUserAccounts(user.$id);
    });
  }

  Future<void> addAccount(String name) async {
    final user = ref.read(authViewModelProvider).value;
    if (user == null) return;

    final repo = ref.read(accountRepositoryProvider);
    await repo.addAccount(user.$id, name);
    await refresh();
  }

  Future<void> updateAccount(String accountId, String name) async {
    final repo = ref.read(accountRepositoryProvider);
    await repo.updateAccount(accountId, name);
    await refresh();
  }

  Future<void> deleteAccount(String accountId) async {
    final repo = ref.read(accountRepositoryProvider);
    await repo.deleteAccount(accountId);
    await refresh();
  }
}

final accountViewModelProvider =
    AsyncNotifierProvider<AccountViewModel, List<AccountModel>>(() {
  return AccountViewModel();
});
