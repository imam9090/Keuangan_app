import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/category_style.dart';
import 'backup_screen.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  DateTime selectedMonth = DateTime.now();

  static const bulanIndo = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final comparison =
        provider.comparisonForMonth(selectedMonth.month, selectedMonth.year);
    final overBudget = provider.overBudgetCategoriesForMonth(
        selectedMonth.month, selectedMonth.year);
    final nearLimit = provider.nearLimitCategoriesForMonth(
        selectedMonth.month, selectedMonth.year);
    final unplanned = provider.unplannedExpensesForMonth(
        selectedMonth.month, selectedMonth.year);

    final totalPlanned =
        provider.totalPlannedForMonth(selectedMonth.month, selectedMonth.year);
    final totalActual =
        provider.totalExpenseForMonth(selectedMonth.month, selectedMonth.year);
    final totalIncome =
        provider.totalIncomeForMonth(selectedMonth.month, selectedMonth.year);
    final sisa = provider.sisaForMonth(selectedMonth.month, selectedMonth.year);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Keuangan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_backup_restore_rounded),
            tooltip: 'Backup & Pulihkan Data',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BackupScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, color: AppColors.primary),
                  onPressed: () => setState(() => selectedMonth =
                      DateTime(selectedMonth.year, selectedMonth.month - 1)),
                ),
                Text(
                  '${bulanIndo[selectedMonth.month - 1]} ${selectedMonth.year}',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right, color: AppColors.primary),
                  onPressed: () => setState(() => selectedMonth =
                      DateTime(selectedMonth.year, selectedMonth.month + 1)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: sisa >= 0
                    ? [AppColors.income, const Color(0xFF1F6B41)]
                    : [AppColors.expense, const Color(0xFF8C3722)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sisa >= 0 ? 'Sisa Bulan Ini' : 'Minus Bulan Ini',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85))),
                const SizedBox(height: 4),
                Text(
                  currencyFormat.format(sisa.abs()),
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  'Pemasukan ${currencyFormat.format(totalIncome)}  −  '
                  'Pengeluaran ${currencyFormat.format(totalActual)}',
                  style: TextStyle(
                      fontSize: 12, color: Colors.white.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _SummaryBox(
                  label: 'Rencana Anggaran',
                  value: totalPlanned,
                  color: AppColors.primary,
                  bg: AppColors.primaryLight,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryBox(
                  label: 'Total Pengeluaran',
                  value: totalActual,
                  color: AppColors.expense,
                  bg: AppColors.expenseLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Notifikasi mendekati limit
          if (nearLimit.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.goldLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.notifications_active_outlined,
                          color: AppColors.gold),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Pengeluaran Anda sudah mendekati batas rencana anggaran',
                          style: TextStyle(
                              color: Color(0xFF8A6417), fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...nearLimit.map((c) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          '${c.category}: ${currencyFormat.format(c.actual)} dari '
                          '${currencyFormat.format(c.planned)} '
                          '(${(c.percentage * 100).toStringAsFixed(0)}%)',
                          style: const TextStyle(
                              color: Color(0xFF8A6417), fontSize: 13),
                        ),
                      )),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Kategori penyebab pembengkakan
          if (overBudget.isNotEmpty) ...[
            const Text('Kategori Penyebab Pembengkakan',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            ...overBudget.map((c) {
              final style = categoryStyleFor(c.category);
              return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.expenseLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: AppColors.expense.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: style.color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(style.icon, color: style.color, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.category,
                                style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(
                              'Rencana: ${currencyFormat.format(c.planned)}  •  '
                              'Aktual: ${currencyFormat.format(c.actual)}',
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '-${currencyFormat.format(c.selisih.abs())}',
                        style: const TextStyle(
                            color: AppColors.expense, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                );
            }),
            const SizedBox(height: 20),
          ],

          // Pengeluaran tak terencana (di luar rencana anggaran sama sekali)
          if (unplanned.isNotEmpty) ...[
            const Text('Pengeluaran Tak Terencana',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 4),
            const Text(
              'Kategori di luar Rencana Anggaran — ikut jadi penyebab pembengkakan',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            ...unplanned.map((c) {
              final style = categoryStyleFor(c.category);
              return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.expenseLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: AppColors.expense.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: style.color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(style.icon, color: style.color, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(c.category,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      Text(
                        currencyFormat.format(c.actual),
                        style: const TextStyle(
                            color: AppColors.expense, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                );
            }),
            const SizedBox(height: 20),
          ],

          const Text('Rencana vs Pengeluaran per Kategori',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 8),
          if (comparison.isEmpty)
            const Text('Belum ada rencana anggaran bulan ini',
                style: TextStyle(color: AppColors.textSecondary))
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: comparison.map((c) => _ComparisonTile(c: c)).toList(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final Color bg;

  const _SummaryBox({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(currencyFormat.format(value),
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: color, fontSize: 15)),
        ],
      ),
    );
  }
}

class _ComparisonTile extends StatelessWidget {
  final BudgetComparison c;
  const _ComparisonTile({required this.c});

  @override
  Widget build(BuildContext context) {
    final progress = c.percentage.clamp(0.0, 1.5);
    final color = c.isOverBudget
        ? AppColors.expense
        : (c.isNearLimit ? AppColors.gold : AppColors.primary);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(c.category, style: const TextStyle(fontWeight: FontWeight.w500)),
              Text(
                '${currencyFormat.format(c.actual)} / ${currencyFormat.format(c.planned)}',
                style: TextStyle(fontSize: 12, color: color),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress > 1.0 ? 1.0 : progress,
              minHeight: 6,
              color: color,
              backgroundColor: AppColors.divider,
            ),
          ),
        ],
      ),
    );
  }
}
