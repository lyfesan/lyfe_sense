import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'profile/profile_page.dart';
import 'expenses/expenses_screen.dart';
import 'income/incomes_screen.dart';
import 'home_screen.dart';

class NavigationIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) => state = index;
}

final navigationIndexProvider = NotifierProvider<NavigationIndexNotifier, int>(() {
  return NavigationIndexNotifier();
});

class NavigationMenu extends ConsumerWidget {
  const NavigationMenu({super.key});

  final List<Widget> screens = const [
    HomeScreen(),
    ExpensesScreen(),
    IncomesScreen(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(navigationIndexProvider);

    return Scaffold(
      body: screens[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          ref.read(navigationIndexProvider.notifier).setIndex(index);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.house_outlined), label: "Home"),
          NavigationDestination(
            icon: Icon(Icons.speaker_notes_outlined),
            label: "Expenses",
          ),
          NavigationDestination(
            icon: Icon(Icons.sticky_note_2_outlined),
            label: "Income",
          ),
          NavigationDestination(icon: Icon(Icons.person_outline), label: "Profile"),
        ],
      ),
    );
  }
}
