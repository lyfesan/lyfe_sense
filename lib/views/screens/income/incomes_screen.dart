import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyfe_sense/models/currency_model.dart';
import 'package:lyfe_sense/services/currency_exchange_service.dart';
import 'package:intl/intl.dart';
import '../../../models/income.dart';
import '../../../viewmodels/income_viewmodel.dart';
import 'add_incomes_screen.dart';
import 'dayincomes_screen.dart';

class IncomesScreen extends ConsumerStatefulWidget {
  const IncomesScreen({super.key});

  @override
  ConsumerState<IncomesScreen> createState() => _IncomesScreenState();
}

class _IncomesScreenState extends ConsumerState<IncomesScreen> {
  int selectedYear = DateTime.now().year;
  int selectedMonth = DateTime.now().month;
  DateTime? _lastTimeBackButtonWasTapped;

  final CurrencyExchangeService _currencyService = CurrencyExchangeService.instance;

  int daysInMonth(int year, int month) {
    var beginningNextMonth =
        (month < 12) ? DateTime(year, month + 1, 1) : DateTime(year + 1, 1, 1);
    return beginningNextMonth.subtract(const Duration(days: 1)).day;
  }

  String _formatCurrency(double amount, Currency activeCurrency, double exchangeRate) {
    final convertedValue = amount * exchangeRate;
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
    final startDate = DateTime(selectedYear, selectedMonth, 1);
    final endDate = DateTime(
      selectedYear,
      selectedMonth,
      daysInMonth(selectedYear, selectedMonth),
      23,
      59,
      59,
    );

    final monthNames = List.generate(
      12,
      (i) => DateFormat.MMMM().format(DateTime(0, i + 1)),
    );
    final years = List.generate(10, (i) => DateTime.now().year - i);
    final incomeState = ref.watch(incomeViewModelProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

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
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Income Summary'),
          centerTitle: true,
          elevation: 0,
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddIncomesScreen()),
            );
          },
          child: const Icon(Icons.add),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Month", style: TextStyle(fontWeight: FontWeight.bold)),
                        DropdownButtonFormField<int>(
                          initialValue: selectedMonth,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          items: List.generate(12, (index) {
                            return DropdownMenuItem(
                              value: index + 1,
                              child: Text(monthNames[index]),
                            );
                          }),
                          onChanged: (value) {
                            if (value != null) setState(() => selectedMonth = value);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Year", style: TextStyle(fontWeight: FontWeight.bold)),
                        DropdownButtonFormField<int>(
                          initialValue: selectedYear,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          items: years.map((year) {
                            return DropdownMenuItem(value: year, child: Text(year.toString()));
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) setState(() => selectedYear = value);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ValueListenableBuilder<Currency>(
                valueListenable: _currencyService.activeCurrencyNotifier,
                builder: (context, activeCurrency, child) {
                  final exchangeRate = _currencyService.exchangeRateNotifier.value;
                  return incomeState.when(
                    data: (allIncomes) {
                      final monthIncomes = allIncomes.where((i) {
                        return i.date.isAfter(startDate.subtract(const Duration(seconds: 1))) &&
                            i.date.isBefore(endDate);
                      }).toList();

                      if (monthIncomes.isEmpty) {
                        return const Center(child: Text('No incomes this month.'));
                      }

                      final grouped = <DateTime, List<Income>>{};
                      for (var e in monthIncomes) {
                        final day = DateTime(e.date.year, e.date.month, e.date.day);
                        grouped.putIfAbsent(day, () => []).add(e);
                      }

                      final sortedDays = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

                      return ListView.builder(
                        itemCount: sortedDays.length,
                        itemBuilder: (context, index) {
                          final day = sortedDays[index];
                          final dayIncomes = grouped[day]!;
                          final total = dayIncomes.fold<double>(0, (sum, e) => sum + e.amount);
                          final formattedTotal = _formatCurrency(total, activeCurrency, exchangeRate);

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      DateFormat('EEEE, d MMMM yyyy').format(day),
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                    Text(
                                      formattedTotal,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: dayIncomes.length,
                                itemBuilder: (context, dIndex) {
                                  final income = dayIncomes[dIndex];
                                  return ListTile(
                                    title: Text(income.name),
                                    subtitle: Text(DateFormat('HH:mm').format(income.date)),
                                    trailing: Text(
                                      _formatCurrency(income.amount, activeCurrency, exchangeRate),
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => DayIncomesScreen(selectedDate: day),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                              const Divider(),
                            ],
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(child: Text('Error loading incomes: $err')),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
