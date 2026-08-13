import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  DBHelper._internal();
  static final DBHelper instance = DBHelper._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'keuangan_app.db');

    return openDatabase(
      path,
      version: 6,
      onCreate: (db, version) async {
        await _createTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Migrasi AMAN — tidak menghapus tabel/data yang sudah ada.
        // Hanya menambahkan tabel/kolom baru yang belum ada.

        // Pastikan semua tabel dasar ada (untuk device yang upgrade dari
        // versi sangat lama yang mungkin belum punya tabel tertentu).
        await db.execute('''
          CREATE TABLE IF NOT EXISTS budget_plans (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            month INTEGER NOT NULL,
            year INTEGER NOT NULL,
            category TEXT NOT NULL,
            plannedAmount REAL NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS expenses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category TEXT NOT NULL,
            amount REAL NOT NULL,
            note TEXT,
            date TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS incomes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category TEXT NOT NULL,
            amount REAL NOT NULL,
            note TEXT,
            date TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS savings (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category TEXT NOT NULL DEFAULT 'Tabungan',
            type TEXT NOT NULL,
            amount REAL NOT NULL,
            note TEXT,
            date TEXT NOT NULL
          )
        ''');

        // Kalau kolom 'category' belum ada di tabel savings versi lama,
        // tambahkan tanpa menghapus data yang sudah ada.
        final savingsCols = await db.rawQuery('PRAGMA table_info(savings)');
        final hasCategory =
            savingsCols.any((col) => col['name'] == 'category');
        if (!hasCategory) {
          await db.execute(
              "ALTER TABLE savings ADD COLUMN category TEXT NOT NULL DEFAULT 'Tabungan'");
        }

        // Kolom 'unit' (Rupiah/Gram) — satu label tabungan sekarang bisa
        // punya isi campuran beberapa satuan.
        final savingsColsAfter = await db.rawQuery('PRAGMA table_info(savings)');
        final hasUnit = savingsColsAfter.any((col) => col['name'] == 'unit');
        if (!hasUnit) {
          await db.execute(
              "ALTER TABLE savings ADD COLUMN unit TEXT NOT NULL DEFAULT 'rupiah'");
        }

        // Tabel label tabungan terpisah — dibuat kalau belum ada.
        await db.execute('''
          CREATE TABLE IF NOT EXISTS savings_labels (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE
          )
        ''');

        // Backfill: label dari data tabungan lama (yang sebelumnya dibuat
        // langsung lewat nama kategori) didaftarkan juga ke tabel label,
        // supaya tetap muncul di daftar meski dibuat sebelum fitur ini ada.
        final existingCategories = await db.rawQuery(
            'SELECT DISTINCT category FROM savings');
        for (final row in existingCategories) {
          final name = row['category'] as String?;
          if (name != null && name.isNotEmpty) {
            await db.insert(
              'savings_labels',
              {'name': name},
              conflictAlgorithm: ConflictAlgorithm.ignore,
            );
          }
        }
      },
    );
  }

  Future<void> _createTables(Database db) async {
    // Rencana anggaran bulanan (kategori + nominal)
    await db.execute('''
      CREATE TABLE budget_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        category TEXT NOT NULL,
        plannedAmount REAL NOT NULL
      )
    ''');

    // Pengeluaran aktual (kategori + nominal)
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        note TEXT,
        date TEXT NOT NULL
      )
    ''');

    // Pemasukan (kategori + nominal + keterangan opsional)
    await db.execute('''
      CREATE TABLE incomes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        note TEXT,
        date TEXT NOT NULL
      )
    ''');

    // Label/kategori tabungan — dibuat terpisah dari mutasi, supaya bisa
    // dibuat labelnya dulu (misal "Tabungan Anak") sebelum ada isinya.
    await db.execute('''
      CREATE TABLE savings_labels (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    // Tabungan - berdiri sendiri, tidak terhubung ke tabel lain, punya
    // kategori/label sendiri (misal: Tabungan Anak) dan bisa berisi
    // campuran satuan (Rupiah dan Gram) dalam label yang sama.
    await db.execute('''
      CREATE TABLE savings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        type TEXT NOT NULL,
        unit TEXT NOT NULL DEFAULT 'rupiah',
        amount REAL NOT NULL,
        note TEXT,
        date TEXT NOT NULL
      )
    ''');
  }

  // ---------- Budget Plans ----------
  Future<int> insertBudgetPlan(Map<String, dynamic> row) async {
    final db = await database;
    row.remove('id');
    return db.insert('budget_plans', row);
  }

  Future<int> deleteBudgetPlan(int id) async {
    final db = await database;
    return db.delete('budget_plans', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getAllBudgetPlans() async {
    final db = await database;
    return db.query('budget_plans', orderBy: 'year DESC, month DESC');
  }

  // ---------- Expenses ----------
  Future<int> insertExpense(Map<String, dynamic> row) async {
    final db = await database;
    row.remove('id');
    return db.insert('expenses', row);
  }

  Future<int> deleteExpense(int id) async {
    final db = await database;
    return db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getAllExpenses() async {
    final db = await database;
    return db.query('expenses', orderBy: 'date DESC');
  }

  // ---------- Incomes ----------
  Future<int> insertIncome(Map<String, dynamic> row) async {
    final db = await database;
    row.remove('id');
    return db.insert('incomes', row);
  }

  Future<int> deleteIncome(int id) async {
    final db = await database;
    return db.delete('incomes', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getAllIncomes() async {
    final db = await database;
    return db.query('incomes', orderBy: 'date DESC');
  }

  // ---------- Savings Labels ----------
  Future<void> insertSavingsLabel(String name) async {
    final db = await database;
    await db.insert(
      'savings_labels',
      {'name': name},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<String>> getAllSavingsLabels() async {
    final db = await database;
    final rows = await db.query('savings_labels', orderBy: 'name ASC');
    return rows.map((r) => r['name'] as String).toList();
  }

  /// Hapus label beserta semua mutasi (transaksi) di dalamnya.
  Future<void> deleteSavingsLabel(String name) async {
    final db = await database;
    await db.delete('savings', where: 'category = ?', whereArgs: [name]);
    await db.delete('savings_labels', where: 'name = ?', whereArgs: [name]);
  }

  // ---------- Savings (mandiri) ----------
  Future<int> insertSavings(Map<String, dynamic> row) async {
    final db = await database;
    row.remove('id');
    return db.insert('savings', row);
  }

  Future<int> deleteSavings(int id) async {
    final db = await database;
    return db.delete('savings', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getAllSavings() async {
    final db = await database;
    return db.query('savings', orderBy: 'date DESC');
  }

  // ---------- Backup & Restore ----------

  /// Ambil semua data dari semua tabel untuk di-backup.
  Future<Map<String, dynamic>> exportAllData() async {
    final db = await database;
    return {
      'budgetPlans': await db.query('budget_plans'),
      'expenses': await db.query('expenses'),
      'incomes': await db.query('incomes'),
      'savings': await db.query('savings'),
      'savingsLabels': await db.query('savings_labels'),
    };
  }

  /// Hapus semua data yang ada sekarang (dipakai sebelum memulihkan backup).
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('budget_plans');
    await db.delete('expenses');
    await db.delete('incomes');
    await db.delete('savings');
    await db.delete('savings_labels');
  }

  /// Pulihkan data dari hasil backup (menimpa data yang ada sekarang).
  Future<void> restoreAllData(Map<String, dynamic> data) async {
    final db = await database;
    await clearAllData();

    await db.transaction((txn) async {
      for (final row in (data['budgetPlans'] as List? ?? [])) {
        final m = Map<String, dynamic>.from(row as Map);
        m.remove('id');
        await txn.insert('budget_plans', m);
      }
      for (final row in (data['expenses'] as List? ?? [])) {
        final m = Map<String, dynamic>.from(row as Map);
        m.remove('id');
        await txn.insert('expenses', m);
      }
      for (final row in (data['incomes'] as List? ?? [])) {
        final m = Map<String, dynamic>.from(row as Map);
        m.remove('id');
        await txn.insert('incomes', m);
      }
      for (final row in (data['savings'] as List? ?? [])) {
        final m = Map<String, dynamic>.from(row as Map);
        m.remove('id');
        await txn.insert('savings', m);
      }
      for (final row in (data['savingsLabels'] as List? ?? [])) {
        final m = Map<String, dynamic>.from(row as Map);
        m.remove('id');
        await txn.insert('savings_labels', m,
            conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    });
  }
}
