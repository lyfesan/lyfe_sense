import 'package:flutter/material.dart';
import 'expense_categories_tab.dart';
import 'income_categories_tab.dart';
import 'add_category_screen.dart';
import '../../../models/category.dart';

class ManageCategoriesScreen extends StatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  State<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Categories'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorWeight: 3.0,
          tabs: const [
            Tab(icon: Icon(Icons.arrow_circle_down_outlined), text: 'Income'),
            Tab(icon: Icon(Icons.arrow_circle_up_outlined), text: 'Expense'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          IncomeCategoriesTab(),
          ExpenseCategoriesTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final initialType = _tabController.index == 0
              ? CategoryType.income
              : CategoryType.expense;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddCategoryScreen(initialType: initialType),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
