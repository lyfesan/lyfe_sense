import 'env.dart';

class AppwriteConfig {
  AppwriteConfig._();

  static String get endpoint => Env.appwriteEndpoint;
  static String get projectId => Env.appwriteProjectId;

  // Database and Collection IDs
  static const String databaseId = 'lyfe_sense_db';
  static const String usersCollectionId = 'users';
  static const String accountsCollectionId = 'accounts';
  static const String categoriesCollectionId = 'categories';
  static const String expensesCollectionId = 'expenses';
  static const String incomesCollectionId = 'incomes';
}
