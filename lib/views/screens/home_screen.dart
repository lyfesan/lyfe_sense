import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:lyfe_sense/models/account.dart';
import 'package:intl/intl.dart';
import 'package:lyfe_sense/models/currency_model.dart';
import 'package:lyfe_sense/services/currency_exchange_service.dart';
import 'package:lyfe_sense/services/notification_service.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../models/app_user.dart';
import '../../models/category.dart';
import '../../models/expense.dart';
import '../../models/income.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/expense_viewmodel.dart';
import '../../viewmodels/income_viewmodel.dart';
import '../../viewmodels/account_viewmodel.dart';
import '../../viewmodels/category_viewmodel.dart';
import 'account/account_screen.dart';
import 'navigation_menu.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final CurrencyExchangeService _currencyService =
      CurrencyExchangeService.instance;
  final PageController _pageController = PageController();
  DateTime? _lastTimeBackButtonWasTapped;

  List<Map<String, dynamic>> topExpenseCategories = [];
  List<Map<String, dynamic>> topIncomeCategories = [];

  @override
  void initState() {
    super.initState();
    NotificationService.initializeNotification();
    scheduleDailyNotification();
  }

  Future<void> scheduleDailyNotification() async {
    String localTimeZone =
        await AwesomeNotifications().getLocalTimeZoneIdentifier();
    await NotificationService.createNotification(
      id: 1,
      title: 'Daily Reminder',
      body: 'It\'s 9 PM! Time to check your finances.',
      largeIcon: 'asset://assets/icons/logo_app.png',
      scheduled: true,
      schedule: NotificationCalendar(
        hour: 21,
        minute: 0,
        second: 0,
        millisecond: 0,
        allowWhileIdle: true,
        timeZone: localTimeZone,
        repeats: true,
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }


  void fetchTopCategories() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 23, 59, 59);

    final expenses = ref.read(expenseViewModelProvider).value ?? [];
    final incomes = ref.read(incomeViewModelProvider).value ?? [];

    final monthExpenses = expenses
        .where((e) =>
            e.date.isAfter(startOfMonth.subtract(const Duration(seconds: 1))) &&
            e.date.isBefore(endOfMonth))
        .toList();
    final monthIncomes = incomes
        .where((i) =>
            i.date.isAfter(startOfMonth.subtract(const Duration(seconds: 1))) &&
            i.date.isBefore(endOfMonth))
        .toList();

    final Map<String, double> expenseTotals = {};
    for (var e in monthExpenses) {
      expenseTotals[e.categoryId] = (expenseTotals[e.categoryId] ?? 0.0) + e.amount;
    }

    final Map<String, double> incomeTotals = {};
    for (var i in monthIncomes) {
      incomeTotals[i.categoryId] = (incomeTotals[i.categoryId] ?? 0.0) + i.amount;
    }

    final sortedExpenses = expenseTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final sortedIncomes = incomeTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    setState(() {
      topExpenseCategories = sortedExpenses
          .take(5)
          .map((e) => {'categoryId': e.key, 'total': e.value})
          .toList();
      topIncomeCategories = sortedIncomes
          .take(5)
          .map((i) => {'categoryId': i.key, 'total': i.value})
          .toList();
    });
  }

  String formatCurrency(
    double value,
    Currency activeCurrency,
    double exchangeRate,
  ) {
    final convertedValue = value * exchangeRate;
    final int decimalDigits = activeCurrency.code == 'IDR' ? 0 : 2;
    final format = NumberFormat.currency(
      locale: 'en_US',
      symbol: '${activeCurrency.symbol} ',
      decimalDigits: decimalDigits,
    );
    return format.format(convertedValue);
  }

  @override
  Widget build(BuildContext context) {
    // Watch auth state so the header rebuilds when profile is updated
    ref.watch(authViewModelProvider);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return; // If already popped, do nothing

        final now = DateTime.now();
        final isFirstTap = _lastTimeBackButtonWasTapped == null ||
            now.difference(_lastTimeBackButtonWasTapped!) > const Duration(seconds: 2);

        if (isFirstTap) {
          _lastTimeBackButtonWasTapped = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tap back again to exit'),
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          // If the second tap is within 2 seconds, close the app
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: ValueListenableBuilder<Currency>(
          valueListenable: _currencyService.activeCurrencyNotifier,
          builder: (context, activeCurrency, child) {
            final exchangeRate = _currencyService.exchangeRateNotifier.value;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  _buildHeader(),
                  const SizedBox(height: 24),
                  _buildAccountCarousel(activeCurrency, exchangeRate),
                  const SizedBox(height: 24),
                  _buildTopCategories(activeCurrency, exchangeRate),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final profileAsync = ref.watch(appUserProfileProvider);

    return profileAsync.when(
      data: (appUser) {
        String name = appUser?.name ?? ref.read(authViewModelProvider).value?.name ?? 'User';
        return Row(
          children: [
            InkWell(
              onTap: () => ref.read(navigationIndexProvider.notifier).setIndex(3),
              child: CircleAvatar(
                radius: 30,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: appUser?.photo != null && appUser!.photo!.isNotEmpty
                    ? CircleAvatar(
                        radius: 28,
                        backgroundImage: NetworkImage(appUser.photo!),
                      )
                    : const Icon(Icons.person, size: 30),
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hello',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        );
      },
      loading: () => Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: const CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 16),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hello', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              SizedBox(height: 4),
              SizedBox(width: 50, height: 10, child: LinearProgressIndicator()),
            ],
          ),
        ],
      ),
      error: (err, stack) => Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Theme.of(context).colorScheme.errorContainer,
            child: const Icon(Icons.error_outline),
          ),
          const SizedBox(width: 16),
          const Text('Error loading name'),
        ],
      ),
    );
  }

  Widget _buildAccountCarousel(Currency activeCurrency, double exchangeRate) {
    final accountState = ref.watch(accountViewModelProvider);

    return accountState.when(
      data: (accounts) {
        if (accounts.isEmpty) {
          return const Center(child: Text("No financial accounts found."));
        }
        final user = ref.read(authViewModelProvider).value;
        final userId = user?.$id ?? '';

        return Column(
          children: [
            SizedBox(
              height: 220,
              child: PageView.builder(
                controller: _pageController,
                itemCount: accounts.length,
                itemBuilder: (context, index) {
                  return _BalanceCard(
                    account: accounts[index],
                    userId: userId,
                    activeCurrency: activeCurrency,
                    exchangeRate: exchangeRate,
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            if (accounts.length > 1)
              SmoothPageIndicator(
                controller: _pageController,
                count: accounts.length,
                effect: WormEffect(
                  dotHeight: 8,
                  dotWidth: 8,
                  activeDotColor: Theme.of(context).primaryColor,
                  paintStyle: PaintingStyle.stroke,
                ),
              ),
          ],
        );
      },
      loading: () => const SizedBox(
        height: 220,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Center(child: Text("Error loading accounts: $error")),
    );
  }

  Widget _buildPieChart(
    List<Map<String, dynamic>> categories,
    String title,
    List<Color> chartColors,
  ) {
    if (categories.isEmpty) {
      return const Center(child: Text("No data available"));
    }

    double total = categories.fold(
      0.0,
      (sum, item) => sum + (item['total'] as double),
    );

    List<PieChartSectionData> sections = [];

    for (int i = 0; i < categories.length; i++) {
      final category = categories[i];
      final value = category['total'] as double;
      final name = category['name'] ?? 'Unknown';
      final color = chartColors[i % chartColors.length];

      final percentage = (value / total) * 100;

      sections.add(
        PieChartSectionData(
          color: color,
          title: '$name\n${percentage.toStringAsFixed(1)}%',
          value: value,
          radius: 80,
          titleStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 10,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(title, style: Theme.of(context).textTheme.titleMedium),
        // const SizedBox(height: 16),
        AspectRatio(
          aspectRatio: 1,
          child: PieChart(
            PieChartData(
              sections: sections,
              borderData: FlBorderData(show: false),
              sectionsSpace: 0,
              centerSpaceRadius: 40,
            ),
          ),
        ),
        const SizedBox(height: 5),
        // Horizontal legend
        Center(
          child: Wrap(
            spacing: 16,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: List.generate(categories.length, (index) {
              final name = categories[index]['name'] ?? 'Unknown';
              final color = chartColors[index % chartColors.length];

              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(name, style: const TextStyle(fontSize: 14)),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildTopCategories(Currency activeCurrency, double exchangeRate) {
    final List<Color> expenseChartColors = [
      Colors.red.shade300,
      Colors.deepOrange.shade300,
      Colors.amber.shade300,
      Colors.greenAccent,
      Colors.brown.shade300,
      Colors.deepPurple.shade300,
      Colors.lightBlueAccent,
    ];

    final List<Color> incomeChartColors = [
      Colors.lightBlueAccent,
      Colors.greenAccent,
      Colors.amber.shade300,
      Colors.deepPurple.shade300,
      Colors.red.shade300,
      Colors.deepOrange.shade300,
      Colors.brown.shade300,
    ];

    final categoryState = ref.watch(categoryViewModelProvider);
    final expenseCategories = categoryState.value?.expenseCategories ?? [];
    final incomeCategories = categoryState.value?.incomeCategories ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Top 5 Expense Categories (This Month)',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        _buildPieChart(topExpenseCategories, '', expenseChartColors),
        const SizedBox(height: 16),
        ListView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: topExpenseCategories.length,
          itemBuilder: (context, index) {
            final item = topExpenseCategories[index];
            final catModel = expenseCategories.firstWhere(
              (c) => c.id == item['categoryId'],
              orElse: () => CategoryModel(id: item['categoryId'] ?? '', name: item['name'] ?? 'Unknown', icon: 'money.png'),
            );
            final categoryName = catModel.name;

            return Column(
              children: [
                const Divider(height: 1),
                ListTile(
                  leading: Image.asset(
                    'assets/icons/${catModel.icon.isNotEmpty ? catModel.icon : 'money.png'}',
                    width: 32,
                    height: 32,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.image_not_supported),
                  ),
                  title: Text(categoryName),
                  trailing: Text(
                    '- ${formatCurrency(item['total'], activeCurrency, exchangeRate)}',
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        Text(
          'Top 5 Income Categories (This Month)',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        _buildPieChart(topIncomeCategories, '', incomeChartColors),
        const SizedBox(height: 16),
        ListView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: topIncomeCategories.length,
          itemBuilder: (context, index) {
            final item = topIncomeCategories[index];
            final catModel = incomeCategories.firstWhere(
              (c) => c.id == item['categoryId'],
              orElse: () => CategoryModel(id: item['categoryId'] ?? '', name: item['name'] ?? 'Unknown', icon: 'money.png'),
            );
            final categoryName = catModel.name;

            return Column(
              children: [
                const Divider(height: 1),
                ListTile(
                  leading: Image.asset(
                    'assets/icons/${catModel.icon.isNotEmpty ? catModel.icon : 'money.png'}',
                    width: 32,
                    height: 32,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.image_not_supported),
                  ),
                  title: Text(categoryName),
                  trailing: Text(
                    '+ ${formatCurrency(item['total'], activeCurrency, exchangeRate)}',
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

// A new widget specifically for the balance card in the PageView
class _BalanceCard extends ConsumerWidget {
  final AccountModel account;
  final String userId;
  final Currency activeCurrency;
  final double exchangeRate;

  const _BalanceCard({
    super.key,
    required this.account,
    required this.userId,
    required this.activeCurrency,
    required this.exchangeRate,
  });

  String formatCurrency(
    double value,
    Currency activeCurrency,
    double exchangeRate,
  ) {
    final convertedValue = value * exchangeRate;
    final int decimalDigits = activeCurrency.code == 'IDR' ? 0 : 2;
    final format = NumberFormat.currency(
      locale: 'en_US',
      symbol: '${activeCurrency.symbol} ',
      decimalDigits: decimalDigits,
    );
    return format.format(convertedValue);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenseState = ref.watch(expenseViewModelProvider);
    final incomeState = ref.watch(incomeViewModelProvider);

    final allExpenses = expenseState.value?.where((e) => e.accountId == account.id).toList() ?? [];
    final allIncomes = incomeState.value?.where((i) => i.accountId == account.id).toList() ?? [];

    // Calculate total balance
    final totalExpenses = allExpenses.fold(
      0.0,
      (sum, item) => sum + item.amount,
    );
    final totalIncomes = allIncomes.fold(
      0.0,
      (sum, item) => sum + item.amount,
    );
    final balance = totalIncomes - totalExpenses;

            // Calculate monthly totals
            final now = DateTime.now();
            final startOfMonth = DateTime(now.year, now.month, 1);
            final endOfMonth = DateTime(now.year, now.month + 1, 0);

            final monthlyExpenses = allExpenses
                .where(
                  (e) =>
                      e.date.isAfter(startOfMonth) &&
                      e.date.isBefore(endOfMonth),
                )
                .fold(0.0, (sum, item) => sum + item.amount);

            final monthlyIncomes = allIncomes
                .where(
                  (i) =>
                      i.date.isAfter(startOfMonth) &&
                      i.date.isBefore(endOfMonth),
                )
                .fold(0.0, (sum, item) => sum + item.amount);

            return GestureDetector(
              // UPDATED: Added GestureDetector for tap functionality
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AccountScreen(account: account),
                  ),
                );
              },
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              account.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            size: 40,
                            color: Colors.grey[600],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formatCurrency(balance, activeCurrency, exchangeRate),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Image.asset(
                                  "assets/icons/expenses.png",
                                  width: 40,
                                  height: 40,
                                ),
                                const SizedBox(width: 15),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Expenses',
                                        style: TextStyle(fontSize: 16),
                                      ),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          formatCurrency(
                                            monthlyExpenses,
                                            activeCurrency,
                                            exchangeRate,
                                          ),
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.red,
                                          ),
                                          maxLines: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Row(
                              children: [
                                Image.asset(
                                  "assets/icons/income.png",
                                  width: 40,
                                  height: 40,
                                ),
                                const SizedBox(width: 15),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Income',
                                        style: TextStyle(fontSize: 16),
                                      ),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          formatCurrency(
                                            monthlyIncomes,
                                            activeCurrency,
                                            exchangeRate,
                                          ),
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green,
                                          ),
                                          maxLines: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
  }
}
