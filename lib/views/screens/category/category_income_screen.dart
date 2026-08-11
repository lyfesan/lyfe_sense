import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'income_categories_tab.dart';

class CategoryIncomeScreen extends ConsumerWidget {
  const CategoryIncomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const IncomeCategoriesTab();
  }
}
