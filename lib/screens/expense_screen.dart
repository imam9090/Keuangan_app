import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/expense_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/category_style.dart';
import '../utils/rupiah_formatter.dart';

class ExpenseScreen extends StatelessWidget {
  const ExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final now = DateTime.now();
    final expensesThisMonth = provider.expensesForMonth(now.month, now.year);
    final total = provider.totalExpenseForMonth(now.month, now.year);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengeluaran')),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(18),
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.expense, Color(0xFF8C3722)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Pengeluaran Bulan Ini',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85))),
                const SizedBox(height: 4),
                Text(
                  currencyFormat.format(total),
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          ),
          Expanded(
            child: expensesThisMonth.isEmpty
                ? const Center(
                    child: Text('Belum ada pengeluaran bulan ini',
                        style: TextStyle(color: AppColors.textSecondary)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: expensesThisMonth.length,
                    itemBuilder: (ctx, i) {
                      final e = expensesThisMonth[i];
                      final style = categoryStyleFor(e.category);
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
                          title: Text(e.category,
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            '${e.date.day}/${e.date.month}/${e.date.year}'
                            '${e.note.isNotEmpty ? ' • ${e.note}' : ''}',
                          ),
                          trailing: Text(currencyFormat.format(e.amount),
                              style: const TextStyle(
                                  color: AppColors.expense, fontWeight: FontWeight.w700)),
                          onLongPress: () => provider.deleteExpense(e.id!),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Pengeluaran'),
        onPressed: () => _showAddDialog(context, provider),
      ),
    );
  }

  Future<void> _showAddDialog(
      BuildContext context, FinanceProvider provider) async {
    final categories = provider.budgetCategories;
    String? selectedCategory = categories.isNotEmpty ? categories.first : null;
    bool useCustomCategory = categories.isEmpty;
    final customCategoryController = TextEditingController();
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    DateTime date = DateTime.now();

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Tambah Pengeluaran'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (categories.isNotEmpty) ...[
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: const Text('Kategori baru (tidak terencana)',
                          style: TextStyle(fontSize: 13)),
                      value: useCustomCategory,
                      onChanged: (v) => setState(() => useCustomCategory = v),
                    ),
                    const SizedBox(height: 4),
                  ],
                  if (useCustomCategory)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: customCategoryController,
                          decoration: const InputDecoration(
                            labelText: 'Kategori Baru',
                            hintText: 'Misal: Servis Motor Mendadak',
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.goldLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Pengeluaran ini akan ditandai sebagai "Tak '
                            'Terencana" di Laporan karena di luar Rencana '
                            'Anggaran.',
                            style: TextStyle(fontSize: 11, color: Color(0xFF8A6417)),
                          ),
                        ),
                      ],
                    )
                  else
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                      items: categories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) => setState(() => selectedCategory = v),
                    ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [RupiahInputFormatter()],
                    decoration: const InputDecoration(labelText: 'Nominal (Rp)'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: noteController,
                    decoration:
                        const InputDecoration(labelText: 'Catatan (opsional)'),
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Tanggal: ${date.day}/${date.month}/${date.year}'),
                    trailing: const Icon(Icons.calendar_today,
                        color: AppColors.primary, size: 20),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: date,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) setState(() => date = picked);
                    },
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
                  final category = useCustomCategory
                      ? customCategoryController.text.trim()
                      : (selectedCategory ?? '');
                  final amount = parseRupiahInput(amountController.text);
                  if (category.isEmpty || amount <= 0) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                          content: Text('Kategori dan nominal harus diisi')),
                    );
                    return;
                  }

                  await provider.addExpense(ExpenseModel(
                    category: category,
                    amount: amount,
                    note: noteController.text.trim(),
                    date: date,
                  ));
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        });
      },
    );
  }
}
