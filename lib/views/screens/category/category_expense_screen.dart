import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyfe_sense/viewmodels/category_viewmodel.dart';
import 'expense_categories_tab.dart';

class CategoryExpenseScreen extends ConsumerWidget {
  const CategoryExpenseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const ExpenseCategoriesTab();
  }
}
