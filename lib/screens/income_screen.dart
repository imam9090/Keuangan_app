import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/income_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/category_style.dart';
import '../utils/rupiah_formatter.dart';

class IncomeScreen extends StatelessWidget {
  const IncomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final now = DateTime.now();
    final incomesThisMonth = provider.incomesForMonth(now.month, now.year);
    final total = provider.totalIncomeForMonth(now.month, now.year);

    return Scaffold(
      appBar: AppBar(title: const Text('Pemasukan')),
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
                colors: [AppColors.income, Color(0xFF1F6B41)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Pemasukan Bulan Ini',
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
            child: incomesThisMonth.isEmpty
                ? const Center(
                    child: Text('Belum ada pemasukan bulan ini',
                        style: TextStyle(color: AppColors.textSecondary)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: incomesThisMonth.length,
                    itemBuilder: (ctx, i) {
                      final inc = incomesThisMonth[i];
                      final style = categoryStyleFor(inc.category);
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
                          title: Text(inc.category,
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            '${inc.date.day}/${inc.date.month}/${inc.date.year}'
                            '${inc.note.isNotEmpty ? ' • ${inc.note}' : ''}',
                          ),
                          trailing: Text('+${currencyFormat.format(inc.amount)}',
                              style: const TextStyle(
                                  color: AppColors.income, fontWeight: FontWeight.w700)),
                          onLongPress: () => provider.deleteIncome(inc.id!),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Pemasukan'),
        onPressed: () => _showAddDialog(context, provider),
      ),
    );
  }

  Future<void> _showAddDialog(
      BuildContext context, FinanceProvider provider) async {
    final categoryController = TextEditingController();
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    DateTime date = DateTime.now();

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Tambah Pemasukan'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: categoryController,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      hintText: 'Misal: Gaji, Bonus, Freelance',
                    ),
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
                        const InputDecoration(labelText: 'Keterangan (opsional)'),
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
                  final category = categoryController.text.trim();
                  final amount = parseRupiahInput(amountController.text);
                  if (category.isEmpty || amount <= 0) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                          content: Text('Kategori dan nominal harus diisi')),
                    );
                    return;
                  }

                  await provider.addIncome(IncomeModel(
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
