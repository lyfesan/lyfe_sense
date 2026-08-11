import 'package:appwrite/appwrite.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/appwrite_config.dart';

class AppwriteClientService {
  late final Client client;
  late final Account account;
  late final Databases databases;
  late final Storage storage;

  AppwriteClientService({
    String? endpoint,
    String? projectId,
  }) {
    client = Client()
      .setEndpoint(endpoint ?? AppwriteConfig.endpoint)
      .setProject(projectId ?? AppwriteConfig.projectId)
      .setSelfSigned(status: true); // Enable for dev testing if self-hosted with custom SSL certificates

    account = Account(client);
    databases = Databases(client);
    storage = Storage(client);
  }
}

// Riverpod Providers for Appwrite Services
final appwriteClientServiceProvider = Provider<AppwriteClientService>((ref) {
  return AppwriteClientService();
});

final appwriteAccountProvider = Provider<Account>((ref) {
  return ref.watch(appwriteClientServiceProvider).account;
});

final appwriteDatabasesProvider = Provider<Databases>((ref) {
  return ref.watch(appwriteClientServiceProvider).databases;
});

final appwriteStorageProvider = Provider<Storage>((ref) {
  return ref.watch(appwriteClientServiceProvider).storage;
});
