import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/category_style.dart';

class SavingsReportScreen extends StatelessWidget {
  const SavingsReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final categories = provider.savingsCategories;

    final rupiahEntries = categories
        .map((c) => MapEntry(c, provider.totalRupiahForSavingsCategory(c)))
        .where((e) => e.value > 0)
        .toList();
    final totalRupiah = rupiahEntries.fold<double>(0, (sum, e) => sum + e.value);

    final gramEntries = categories
        .map((c) => MapEntry(c, provider.totalGramForSavingsCategory(c)))
        .where((e) => e.value > 0)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Tabungan')),
      body: categories.isEmpty
          ? const Center(
              child: Text('Belum ada data tabungan',
                  style: TextStyle(color: AppColors.textSecondary)))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _SummaryBox(
                        label: 'Total Tabungan (Rp)',
                        value: currencyFormat.format(provider.totalTabungan),
                        color: AppColors.gold,
                        bg: AppColors.goldLight,
                      ),
                    ),
                    if (provider.totalGoldGrams != 0) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SummaryBox(
                          label: 'Total Emas',
                          value: '${provider.totalGoldGrams.toStringAsFixed(2)} gram',
                          color: const Color(0xFFAD8A24),
                          bg: AppColors.goldLight,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 24),

                if (rupiahEntries.isNotEmpty) ...[
                  const Text('Proporsi Tabungan (Rupiah)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 44,
                        sections: rupiahEntries.map((e) {
                          final style = categoryStyleFor(e.key);
                          final percent =
                              totalRupiah <= 0 ? 0 : (e.value / totalRupiah * 100);
                          return PieChartSectionData(
                            value: e.value,
                            color: style.color,
                            title: '${percent.toStringAsFixed(0)}%',
                            radius: 46,
                            titleStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...rupiahEntries.map((e) {
                    final style = categoryStyleFor(e.key);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                                color: style.color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(e.key)),
                          Text(currencyFormat.format(e.value),
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                ],

                if (gramEntries.isNotEmpty) ...[
                  const Text('Tabungan Emas per Label (gram)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 8),
                  ...gramEntries.map((e) {
                    final style = categoryStyleFor(e.key);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: style.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.circle,
                              color: AppColors.gold, size: 20),
                        ),
                        title: Text(e.key,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        trailing: Text('${e.value.toStringAsFixed(2)} gram',
                            style: const TextStyle(
                                color: AppColors.gold, fontWeight: FontWeight.w700)),
                      ),
                    );
                  }),
                ],
              ],
            ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String label;
  final String value;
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
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: color, fontSize: 15)),
        ],
      ),
    );
  }
}
