import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyfe_sense/services/currency_exchange_service.dart';
import 'package:lyfe_sense/views/screens/auth/auth_gate.dart';
import 'package:lyfe_sense/views/themes/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CurrencyExchangeService.instance.initialize();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LyfeSense',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AuthGate(),
    );
  }
}
