import 'dart:async';
import 'package:appwrite/models.dart' as appwrite_models;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/auth_repository.dart';
import '../models/app_user.dart';
import '../services/user_data_init_service.dart';

class AuthViewModel extends AsyncNotifier<appwrite_models.User?> {
  @override
  FutureOr<appwrite_models.User?> build() async {
    final repo = ref.watch(authRepositoryProvider);
    final user = await repo.getCurrentUser();
    
    if (user != null) {
      // Ensure data is initialized on app start if user is logged in
      ref.read(userDataInitServiceProvider).initializeUserData(user);
    }
    
    return user;
  }

  Future<void> signIn({required String email, required String password}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      await repo.signIn(email: email, password: password);
      final user = await repo.getCurrentUser();
      
      if (user != null) {
        // Initialize user data if it doesn't exist
        await ref.read(userDataInitServiceProvider).initializeUserData(user);
      }
      
      return user;
    });
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.signUp(email: email, password: password, name: name);
      
      if (user != null) {
        // Initialize user data for new user
        await ref.read(userDataInitServiceProvider).initializeUserData(user);
      }
      
      return user;
    });
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      await repo.signOut();
      return null;
    });
  }

  Future<AppUser?> getProfile() async {
    final currentUser = state.value;
    if (currentUser == null) return null;
    final repo = ref.read(authRepositoryProvider);
    return await repo.getAppProfile(currentUser.$id);
  }

  Future<void> refreshUser() async {
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      return await repo.getCurrentUser();
    });
  }
}

// Riverpod Providers
final authViewModelProvider =
    AsyncNotifierProvider<AuthViewModel, appwrite_models.User?>(() {
  return AuthViewModel();
});

final appUserProfileProvider = FutureProvider<AppUser?>((ref) async {
  final user = ref.watch(authViewModelProvider).value;
  if (user == null) return null;
  final repo = ref.watch(authRepositoryProvider);
  return await repo.getAppProfile(user.$id);
});
