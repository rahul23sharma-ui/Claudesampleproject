/// Represents a single financial transaction (income or expense).
class Transaction {
  final int? id;
  final double amount;
  final String type; // 'income' or 'expense'
  final String category;
  final DateTime date;
  final String? note;

  const Transaction({
    this.id,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note,
  });

  bool get isExpense => type == 'expense';
  bool get isIncome => type == 'income';

  /// Converts the transaction to a map for SQLite storage.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'type': type,
      'category': category,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  /// Creates a Transaction from a SQLite map.
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as int?,
      amount: (map['amount'] as num).toDouble(),
      type: map['type'] as String,
      category: map['category'] as String,
      date: DateTime.parse(map['date'] as String),
      note: map['note'] as String?,
    );
  }

  /// Returns a copy of this transaction with given fields updated.
  Transaction copyWith({
    int? id,
    double? amount,
    String? type,
    String? category,
    DateTime? date,
    String? note,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  @override
  String toString() =>
      'Transaction(id: $id, amount: $amount, type: $type, category: $category, date: $date)';
}

/// Available transaction categories.
class TransactionCategory {
  static const List<String> expenseCategories = [
    'Food',
    'Travel',
    'Bills',
    'Shopping',
    'Health',
    'Entertainment',
    'Other',
  ];

  static const List<String> incomeCategories = [
    'Salary',
    'Freelance',
    'Investment',
    'Gift',
    'Other',
  ];

  static List<String> all = [
    ...incomeCategories,
    ...expenseCategories,
  ];

  /// Returns a Material icon for a given category name.
  static String iconFor(String category) {
    const map = {
      'Food': '🍔',
      'Travel': '✈️',
      'Bills': '📄',
      'Shopping': '🛍️',
      'Health': '💊',
      'Entertainment': '🎬',
      'Salary': '💼',
      'Freelance': '💻',
      'Investment': '📈',
      'Gift': '🎁',
      'Other': '📦',
    };
    return map[category] ?? '📦';
  }
}
