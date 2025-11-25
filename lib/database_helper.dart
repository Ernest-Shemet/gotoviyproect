import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB("family_app.db");
    return _db!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // ---------------------- CREATE TABLES -----------------------
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        login TEXT PRIMARY KEY,
        password TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE families(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_login TEXT,
        name TEXT,
        total_budget REAL,
        FOREIGN KEY (user_login) REFERENCES users(login)
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        family_id INTEGER,
        name TEXT,
        amount REAL,
        FOREIGN KEY (family_id) REFERENCES families(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE incomes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        family_id INTEGER,
        name TEXT,
        amount REAL,
        FOREIGN KEY (family_id) REFERENCES families(id)
      )
    ''');
  }

  // ---------------------- UPGRADE -----------------------
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE incomes(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          family_id INTEGER,
          name TEXT,
          amount REAL,
          FOREIGN KEY (family_id) REFERENCES families(id)
        );
      ''');
    }
  }

  // ---------------------- USERS -----------------------
  Future<void> insertUser(String login, String password) async {
    final db = await database;
    await db.insert('users', {'login': login, 'password': password});
  }

  Future<Map<String, dynamic>?> getUser(String login) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'login = ?',
      whereArgs: [login],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<bool> checkLogin(String login, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'login = ? AND password = ?',
      whereArgs: [login, password],
    );
    return result.isNotEmpty;
  }

  // ---------------------- FAMILIES -----------------------
  Future<int> createFamily(String login, String name, double budget) async {
    final db = await database;
    return await db.insert('families', {
      'user_login': login,
      'name': name,
      'total_budget': budget,
    });
  }

  Future<Map<String, dynamic>?> getFamilyByUser(String login) async {
    final db = await database;
    final result = await db.query(
      'families',
      where: 'user_login = ?',
      whereArgs: [login],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<void> updateFamily(int id, String name, double budget) async {
    final db = await database;
    await db.update(
      'families',
      {
        'name': name,
        'total_budget': budget,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ---------------------- EXPENSES -----------------------
  Future<void> addExpense(int familyId, String name, double amount) async {
    final db = await database;
    await db.insert('expenses', {
      'family_id': familyId,
      'name': name,
      'amount': amount,
    });
  }

  Future<List<Map<String, dynamic>>> getExpenses(int familyId) async {
    final db = await database;
    return await db.query(
      'expenses',
      where: 'family_id = ?',
      whereArgs: [familyId],
    );
  }

  Future<void> updateExpense(int id, String name, double amount) async {
    final db = await database;
    await db.update(
      'expenses',
      {
        'name': name,
        'amount': amount,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteExpense(int id) async {
    final db = await database;
    await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ---------------------- INCOMES -----------------------
  Future<void> addIncome(int familyId, String name, double amount) async {
    final db = await database;
    await db.insert('incomes', {
      'family_id': familyId,
      'name': name,
      'amount': amount,
    });
  }

  Future<List<Map<String, dynamic>>> getIncomes(int familyId) async {
    final db = await database;
    return await db.query(
      'incomes',
      where: 'family_id = ?',
      whereArgs: [familyId],
    );
  }

  Future<void> updateIncome(int id, String name, double amount) async {
    final db = await database;
    await db.update(
      'incomes',
      {
        'name': name,
        'amount': amount,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteIncome(int id) async {
    final db = await database;
    await db.delete(
      'incomes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}