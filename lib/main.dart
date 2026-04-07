import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/transaction_provider.dart';
import 'screens/main_scaffold.dart';
import 'theme/app_theme.dart';

void main() {
  // Ensure Flutter engine is ready before using platform channels (sqflite).
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // Create the provider and kick off data loading immediately.
      create: (_) => TransactionProvider()..loadTransactions(),
      child: MaterialApp(
        title: 'Expense Tracker',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const MainScaffold(),
      ),
    );
  }
}
