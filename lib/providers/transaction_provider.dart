import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';

/// Central state store for all transactions and derived calculations.
/// Widgets call notifyListeners-backed getters to stay in sync.
class TransactionProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  List<Transaction> _transactions = [];
  bool _isLoading = false;

  // ─── Getters ────────────────────────────────────────────────────────────────

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;

  /// The 5 most recent transactions (for dashboard preview).
  List<Transaction> get recentTransactions =>
      _transactions.take(5).toList();

  /// Total balance = sum of all income − sum of all expenses.
  double get totalBalance => totalIncome - totalExpense;

  /// All-time total income.
  double get totalIncome => _transactions
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  /// All-time total expense.
  double get totalExpense => _transactions
      .where((t) => t.isExpense)
      .fold(0.0, (sum, t) => sum + t.amount);

  // ─── Monthly Helpers ────────────────────────────────────────────────────────

  List<Transaction> _forCurrentMonth(List<Transaction> src) {
    final now = DateTime.now();
    return src
        .where((t) => t.date.year == now.year && t.date.month == now.month)
        .toList();
  }

  List<Transaction> get currentMonthTransactions =>
      _forCurrentMonth(_transactions);

  double get monthlyIncome => _forCurrentMonth(_transactions)
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get monthlyExpense => _forCurrentMonth(_transactions)
      .where((t) => t.isExpense)
      .fold(0.0, (sum, t) => sum + t.amount);

  // ─── Category Breakdown (expenses only) ─────────────────────────────────────

  /// Returns a map of {category: totalAmount} for expense transactions.
  Map<String, double> get expenseByCategory {
    final Map<String, double> result = {};
    for (final t in _transactions.where((t) => t.isExpense)) {
      result[t.category] = (result[t.category] ?? 0) + t.amount;
    }
    return result;
  }

  /// Same as expenseByCategory but limited to the current month.
  Map<String, double> get monthlyExpenseByCategory {
    final Map<String, double> result = {};
    for (final t in currentMonthTransactions.where((t) => t.isExpense)) {
      result[t.category] = (result[t.category] ?? 0) + t.amount;
    }
    return result;
  }

  // ─── Data Loading ───────────────────────────────────────────────────────────

  /// Loads all transactions from SQLite. Called once on startup.
  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();

    _transactions = await _db.fetchAll();

    // On first launch, seed with demo data for a better preview experience.
    if (_transactions.isEmpty) {
      await _db.seedDemoData();
      _transactions = await _db.fetchAll();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Loads transactions with optional filters (used by TransactionsScreen).
  Future<List<Transaction>> loadFiltered({
    DateTime? from,
    DateTime? to,
    String? category,
    String? type,
  }) async {
    return _db.fetchFiltered(from: from, to: to, category: category, type: type);
  }

  // ─── CRUD ───────────────────────────────────────────────────────────────────

  /// Adds a new transaction and refreshes state.
  Future<void> addTransaction(Transaction transaction) async {
    await _db.insert(transaction);
    await _refreshFromDb();
  }

  /// Updates an existing transaction and refreshes state.
  Future<void> updateTransaction(Transaction transaction) async {
    await _db.update(transaction);
    await _refreshFromDb();
  }

  /// Deletes a transaction by id and refreshes state.
  Future<void> deleteTransaction(int id) async {
    await _db.delete(id);
    await _refreshFromDb();
  }

  Future<void> _refreshFromDb() async {
    _transactions = await _db.fetchAll();
    notifyListeners();
  }
}
