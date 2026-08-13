import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/budget_plan_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/category_style.dart';
import '../utils/rupiah_formatter.dart';

class BudgetPlanScreen extends StatefulWidget {
  const BudgetPlanScreen({super.key});

  @override
  State<BudgetPlanScreen> createState() => _BudgetPlanScreenState();
}

class _BudgetPlanScreenState extends State<BudgetPlanScreen> {
  DateTime selectedMonth = DateTime.now();

  static const bulanIndo = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final plans = provider.plansForMonth(selectedMonth.month, selectedMonth.year);
    final total = provider.totalPlannedForMonth(selectedMonth.month, selectedMonth.year);

    return Scaffold(
      appBar: AppBar(title: const Text('Rencana Anggaran Bulanan')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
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
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: AppColors.primary),
                    onPressed: () => setState(() => selectedMonth =
                        DateTime(selectedMonth.year, selectedMonth.month + 1)),
                  ),
                ],
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text('Total Rencana Anggaran Bulan Ini',
                      style: TextStyle(color: AppColors.primary, fontSize: 13)),
                ),
                const SizedBox(width: 8),
                Text(currencyFormat.format(total),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        fontSize: 15)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: plans.isEmpty
                ? const Center(
                    child: Text('Belum ada rencana anggaran bulan ini',
                        style: TextStyle(color: AppColors.textSecondary)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: plans.length,
                    itemBuilder: (ctx, i) {
                      final p = plans[i];
                      final style = categoryStyleFor(p.category);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: style.color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(style.icon, color: style.color, size: 20),
                          ),
                          title: Text(p.category,
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(currencyFormat.format(p.plannedAmount),
                                  style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700)),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: AppColors.expense, size: 22),
                                onPressed: () =>
                                    _confirmDelete(context, provider, p.id!, p.category),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Tambah Rencana'),
        onPressed: () => _showAddDialog(context, provider, selectedMonth),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    FinanceProvider provider,
    int id,
    String category,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Rencana Anggaran'),
        content: Text('Yakin ingin menghapus rencana "$category"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.deleteBudgetPlan(id);
    }
  }

  Future<void> _showAddDialog(
    BuildContext context,
    FinanceProvider provider,
    DateTime month,
  ) async {
    final categoryController = TextEditingController();
    final amountController = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Tambah Rencana Anggaran'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    hintText: 'Misal: Makan, Transport, Belanja',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [RupiahInputFormatter()],
                  decoration: const InputDecoration(labelText: 'Nominal (Rp)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final category = categoryController.text.trim();
                final amount = parseRupiahInput(amountController.text);
                if (category.isEmpty || amount <= 0) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                        content: Text('Kategori dan nominal harus diisi')),
                  );
                  return;
                }

                await provider.addBudgetPlan(BudgetPlanModel(
                  month: month.month,
                  year: month.year,
                  category: category,
                  plannedAmount: amount,
                ));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }
}
