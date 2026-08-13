import 'package:flutter/foundation.dart';
import '../db/db_helper.dart';
import '../models/budget_plan_model.dart';
import '../models/expense_model.dart';
import '../models/income_model.dart';
import '../models/savings_model.dart';

/// Perbandingan rencana anggaran vs pengeluaran aktual untuk satu kategori.
class BudgetComparison {
  final String category;
  final double planned;
  final double actual;

  BudgetComparison({
    required this.category,
    required this.planned,
    required this.actual,
  });

  double get percentage => planned <= 0 ? 0 : actual / planned;
  double get selisih => planned - actual;

  /// Sudah melebihi rencana anggaran -> penyebab pembengkakan
  bool get isOverBudget => planned > 0 && actual > planned;

  /// Mendekati batas (80% - 99%) tapi belum melebihi
  bool get isNearLimit => planned > 0 && percentage >= 0.8 && percentage < 1.0;
}

class FinanceProvider extends ChangeNotifier {
  final DBHelper _db = DBHelper.instance;

  List<BudgetPlanModel> budgetPlans = [];
  List<ExpenseModel> expenses = [];
  List<IncomeModel> incomes = [];
  List<SavingsModel> savings = [];
  List<String> savingsLabels = [];

  bool isLoading = false;

  Future<void> loadAll() async {
    isLoading = true;
    notifyListeners();

    final planRows = await _db.getAllBudgetPlans();
    budgetPlans = planRows.map((e) => BudgetPlanModel.fromMap(e)).toList();

    final expenseRows = await _db.getAllExpenses();
    expenses = expenseRows.map((e) => ExpenseModel.fromMap(e)).toList();

    final incomeRows = await _db.getAllIncomes();
    incomes = incomeRows.map((e) => IncomeModel.fromMap(e)).toList();

    final savRows = await _db.getAllSavings();
    savings = savRows.map((e) => SavingsModel.fromMap(e)).toList();

    savingsLabels = await _db.getAllSavingsLabels();

    isLoading = false;
    notifyListeners();
  }

  // ---------- Rencana Anggaran ----------
  Future<void> addBudgetPlan(BudgetPlanModel p) async {
    await _db.insertBudgetPlan(p.toMap());
    await loadAll();
  }

  Future<void> deleteBudgetPlan(int id) async {
    await _db.deleteBudgetPlan(id);
    await loadAll();
  }

  List<BudgetPlanModel> plansForMonth(int month, int year) {
    return budgetPlans.where((p) => p.month == month && p.year == year).toList();
  }

  double totalPlannedForMonth(int month, int year) {
    return plansForMonth(month, year)
        .fold(0.0, (sum, p) => sum + p.plannedAmount);
  }

  /// Daftar kategori unik yang pernah diinput di Rencana Anggaran (semua bulan),
  /// dipakai sebagai pilihan kategori saat input Pengeluaran agar penamaannya
  /// selalu konsisten (tidak ada "makan" vs "mkn").
  List<String> get budgetCategories {
    final set = budgetPlans.map((p) => p.category).toSet().toList();
    set.sort();
    return set;
  }

  // ---------- Pengeluaran ----------
  Future<void> addExpense(ExpenseModel e) async {
    await _db.insertExpense(e.toMap());
    await loadAll();
  }

  Future<void> deleteExpense(int id) async {
    await _db.deleteExpense(id);
    await loadAll();
  }

  List<ExpenseModel> expensesForMonth(int month, int year) {
    return expenses
        .where((e) => e.date.month == month && e.date.year == year)
        .toList();
  }

  double totalExpenseForMonth(int month, int year) {
    return expensesForMonth(month, year)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  // ---------- Pemasukan ----------
  Future<void> addIncome(IncomeModel i) async {
    await _db.insertIncome(i.toMap());
    await loadAll();
  }

  Future<void> deleteIncome(int id) async {
    await _db.deleteIncome(id);
    await loadAll();
  }

  List<IncomeModel> incomesForMonth(int month, int year) {
    return incomes
        .where((i) => i.date.month == month && i.date.year == year)
        .toList();
  }

  double totalIncomeForMonth(int month, int year) {
    return incomesForMonth(month, year).fold(0.0, (sum, i) => sum + i.amount);
  }

  /// Sisa = total pemasukan - total pengeluaran bulan tersebut
  double sisaForMonth(int month, int year) {
    return totalIncomeForMonth(month, year) - totalExpenseForMonth(month, year);
  }

  // ---------- Tabungan (mandiri, tidak terhubung ke mana pun) ----------
  Future<void> addSavings(SavingsModel s) async {
    await _db.insertSavings(s.toMap());
    await loadAll();
  }

  Future<void> deleteSavings(int id) async {
    await _db.deleteSavings(id);
    await loadAll();
  }

  /// Total tabungan dalam Rupiah — dari semua label, hanya entri bersatuan Rupiah.
  double get totalTabungan {
    double total = 0;
    for (final s in savings) {
      if (s.unit != SavingsUnit.rupiah) continue;
      total += s.type == SavingsType.deposit ? s.amount : -s.amount;
    }
    return total;
  }

  /// Total berat emas (gram) — dari semua label, hanya entri bersatuan gram.
  double get totalGoldGrams {
    double total = 0;
    for (final s in savings) {
      if (s.unit != SavingsUnit.gram) continue;
      total += s.type == SavingsType.deposit ? s.amount : -s.amount;
    }
    return total;
  }

  /// Buat label tabungan baru (hanya nama, belum ada isinya) — misal
  /// "Tabungan Anak". Isi/nominalnya baru diinput setelah label ini dibuka.
  Future<void> createSavingsLabel(String name) async {
    await _db.insertSavingsLabel(name);
    await loadAll();
  }

  /// Hapus label tabungan beserta seluruh riwayat mutasi di dalamnya.
  Future<void> deleteSavingsLabel(String name) async {
    await _db.deleteSavingsLabel(name);
    await loadAll();
  }

  // ---------- Backup & Restore ----------
  Future<Map<String, dynamic>> exportBackup() async {
    return _db.exportAllData();
  }

  Future<void> restoreBackup(Map<String, dynamic> data) async {
    await _db.restoreAllData(data);
    await loadAll();
  }

  /// Daftar label tabungan yang sudah dibuat.
  List<String> get savingsCategories => savingsLabels;

  /// Total Rupiah untuk satu label tertentu
  double totalRupiahForSavingsCategory(String category) {
    double total = 0;
    for (final s
        in savings.where((s) => s.category == category && s.unit == SavingsUnit.rupiah)) {
      total += s.type == SavingsType.deposit ? s.amount : -s.amount;
    }
    return total;
  }

  /// Total gram emas untuk satu label tertentu
  double totalGramForSavingsCategory(String category) {
    double total = 0;
    for (final s
        in savings.where((s) => s.category == category && s.unit == SavingsUnit.gram)) {
      total += s.type == SavingsType.deposit ? s.amount : -s.amount;
    }
    return total;
  }

  /// Riwayat mutasi untuk satu kategori tabungan (semua satuan)
  List<SavingsModel> savingsForCategory(String category) {
    return savings.where((s) => s.category == category).toList();
  }

  // ---------- Laporan: rencana vs aktual per kategori ----------
  List<BudgetComparison> comparisonForMonth(int month, int year) {
    final plans = plansForMonth(month, year);
    final expensesThisMonth = expensesForMonth(month, year);

    return plans.map((plan) {
      final actual = expensesThisMonth
          .where((e) => e.category == plan.category)
          .fold<double>(0, (sum, e) => sum + e.amount);
      return BudgetComparison(
        category: plan.category,
        planned: plan.plannedAmount,
        actual: actual,
      );
    }).toList();
  }

  /// Kategori yang menyebabkan pembengkakan (sudah melebihi rencana)
  List<BudgetComparison> overBudgetCategoriesForMonth(int month, int year) {
    return comparisonForMonth(month, year).where((c) => c.isOverBudget).toList();
  }

  /// Kategori yang mendekati batas rencana anggaran (belum melebihi)
  List<BudgetComparison> nearLimitCategoriesForMonth(int month, int year) {
    return comparisonForMonth(month, year).where((c) => c.isNearLimit).toList();
  }

  /// Pengeluaran dengan kategori yang TIDAK ada di Rencana Anggaran bulan ini —
  /// artinya pengeluaran tak terduga/tak terencana. Ini juga penyebab
  /// pembengkakan keuangan karena sama sekali di luar rencana.
  List<BudgetComparison> unplannedExpensesForMonth(int month, int year) {
    final plannedCategories =
        plansForMonth(month, year).map((p) => p.category).toSet();
    final expensesThisMonth = expensesForMonth(month, year);

    final Map<String, double> grouped = {};
    for (final e in expensesThisMonth) {
      if (!plannedCategories.contains(e.category)) {
        grouped[e.category] = (grouped[e.category] ?? 0) + e.amount;
      }
    }

    return grouped.entries
        .map((entry) => BudgetComparison(
              category: entry.key,
              planned: 0,
              actual: entry.value,
            ))
        .toList();
  }
}
