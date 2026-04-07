import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/transaction.dart';

/// Handles all SQLite database operations for transactions.
class DatabaseService {
  static const _dbName = 'expense_tracker.db';
  static const _dbVersion = 1;
  static const _tableName = 'transactions';

  // Singleton pattern — only one DB instance throughout the app lifetime.
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createTable,
    );
  }

  Future<void> _createTable(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        amount   REAL    NOT NULL,
        type     TEXT    NOT NULL,
        category TEXT    NOT NULL,
        date     TEXT    NOT NULL,
        note     TEXT
      )
    ''');
  }

  // ─── CRUD Operations ────────────────────────────────────────────────────────

  /// Inserts a new transaction and returns its auto-generated id.
  Future<int> insert(Transaction transaction) async {
    final db = await database;
    final map = transaction.toMap()..remove('id'); // let DB assign the id
    return db.insert(_tableName, map);
  }

  /// Updates an existing transaction. Returns number of rows affected.
  Future<int> update(Transaction transaction) async {
    final db = await database;
    return db.update(
      _tableName,
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  /// Deletes a transaction by id. Returns number of rows affected.
  Future<int> delete(int id) async {
    final db = await database;
    return db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Fetches all transactions ordered by date descending (newest first).
  Future<List<Transaction>> fetchAll() async {
    final db = await database;
    final maps = await db.query(
      _tableName,
      orderBy: 'date DESC',
    );
    return maps.map(Transaction.fromMap).toList();
  }

  /// Fetches transactions within an optional date range and/or category/type.
  Future<List<Transaction>> fetchFiltered({
    DateTime? from,
    DateTime? to,
    String? category,
    String? type,
  }) async {
    final db = await database;

    final conditions = <String>[];
    final args = <dynamic>[];

    if (from != null) {
      conditions.add('date >= ?');
      args.add(from.toIso8601String());
    }
    if (to != null) {
      conditions.add('date <= ?');
      args.add(to.toIso8601String());
    }
    if (category != null && category.isNotEmpty) {
      conditions.add('category = ?');
      args.add(category);
    }
    if (type != null && type.isNotEmpty) {
      conditions.add('type = ?');
      args.add(type);
    }

    final where = conditions.isEmpty ? null : conditions.join(' AND ');

    final maps = await db.query(
      _tableName,
      where: where,
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'date DESC',
    );
    return maps.map(Transaction.fromMap).toList();
  }

  /// Seeds the database with sample transactions for first-run preview.
  Future<void> seedDemoData() async {
    final now = DateTime.now();
    final demos = [
      Transaction(
        amount: 3500,
        type: 'income',
        category: 'Salary',
        date: DateTime(now.year, now.month, 1),
        note: 'Monthly salary',
      ),
      Transaction(
        amount: 120,
        type: 'expense',
        category: 'Food',
        date: DateTime(now.year, now.month, 3),
        note: 'Grocery run',
      ),
      Transaction(
        amount: 45,
        type: 'expense',
        category: 'Travel',
        date: DateTime(now.year, now.month, 5),
        note: 'Uber rides',
      ),
      Transaction(
        amount: 200,
        type: 'expense',
        category: 'Bills',
        date: DateTime(now.year, now.month, 7),
        note: 'Electricity bill',
      ),
      Transaction(
        amount: 500,
        type: 'income',
        category: 'Freelance',
        date: DateTime(now.year, now.month, 10),
        note: 'Design project',
      ),
      Transaction(
        amount: 80,
        type: 'expense',
        category: 'Shopping',
        date: DateTime(now.year, now.month, 12),
        note: 'New shirt',
      ),
      Transaction(
        amount: 30,
        type: 'expense',
        category: 'Entertainment',
        date: DateTime(now.year, now.month, 14),
        note: 'Netflix & Spotify',
      ),
      Transaction(
        amount: 60,
        type: 'expense',
        category: 'Health',
        date: DateTime(now.year, now.month, 16),
        note: 'Pharmacy',
      ),
    ];

    for (final t in demos) {
      await insert(t);
    }
  }
}
