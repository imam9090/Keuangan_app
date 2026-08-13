import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/savings_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/category_style.dart';
import '../utils/rupiah_formatter.dart';
import '../utils/savings_unit.dart';
import 'savings_report_screen.dart';

class SavingsScreen extends StatelessWidget {
  const SavingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final categories = provider.savingsCategories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tabungan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.insights_rounded),
            tooltip: 'Laporan Tabungan',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SavingsReportScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.gold, Color(0xFFA87A24)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Tabungan (Rupiah)',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85))),
                const SizedBox(height: 4),
                Text(
                  currencyFormat.format(provider.totalTabungan),
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                if (provider.totalGoldGrams != 0) ...[
                  const SizedBox(height: 12),
                  Divider(color: Colors.white.withValues(alpha: 0.25)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.circle, color: Colors.white, size: 8),
                      const SizedBox(width: 8),
                      Text('Total Emas',
                          style:
                              TextStyle(color: Colors.white.withValues(alpha: 0.85))),
                      const Spacer(),
                      Text(
                        '${provider.totalGoldGrams.toStringAsFixed(2)} gram',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: categories.isEmpty
                ? const Center(
                    child: Text('Belum ada tabungan. Tambahkan dulu labelnya.',
                        style: TextStyle(color: AppColors.textSecondary)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: categories.length,
                    itemBuilder: (ctx, i) {
                      final cat = categories[i];
                      final totalRp = provider.totalRupiahForSavingsCategory(cat);
                      final totalGram = provider.totalGramForSavingsCategory(cat);
                      final style = categoryStyleFor(cat);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SavingsCategoryDetailScreen(category: cat),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: style.color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(Icons.savings_rounded,
                                      color: style.color, size: 24),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(cat,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15)),
                                      const SizedBox(height: 3),
                                      if (totalRp != 0)
                                        Text(currencyFormat.format(totalRp),
                                            style: const TextStyle(
                                                color: AppColors.gold,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 13)),
                                      if (totalGram != 0)
                                        Text(
                                          '${totalGram.toStringAsFixed(2)} gram emas',
                                          style: const TextStyle(
                                              color: Color(0xFFAD8A24),
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13),
                                        ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right,
                                    color: AppColors.textSecondary),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: AppColors.expense, size: 22),
                                  onPressed: () =>
                                      _confirmDeleteLabel(context, provider, cat),
                                ),
                              ],
                            ),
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
        label: const Text('Buat Label'),
        onPressed: () => _showCreateLabelDialog(context, provider),
      ),
    );
  }

  Future<void> _confirmDeleteLabel(
    BuildContext context,
    FinanceProvider provider,
    String category,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Label Tabungan'),
        content: Text(
          'Yakin ingin menghapus label "$category"? Semua riwayat mutasi '
          'di dalamnya akan ikut terhapus dan tidak bisa dikembalikan.',
        ),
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
      await provider.deleteSavingsLabel(category);
    }
  }

  Future<void> _showCreateLabelDialog(
      BuildContext context, FinanceProvider provider) async {
    final nameController = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setState) {
          final trimmed = nameController.text.trim();
          final alreadyExists = provider.savingsCategories
              .any((c) => c.toLowerCase() == trimmed.toLowerCase());

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Buat Label Tabungan'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Nama Label',
                    hintText: 'Misal: Tabungan Anak, Dana Darurat, Tabungan Emas',
                    errorText: alreadyExists
                        ? 'Label ini sudah pernah dibuat sebelumnya'
                        : null,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Nominal/isinya diinput nanti setelah label ini dibuka.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: trimmed.isEmpty || alreadyExists
                    ? null
                    : () async {
                        await provider.createSavingsLabel(trimmed);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                child: const Text('Buat'),
              ),
            ],
          );
        });
      },
    );
  }
}

/// Detail riwayat mutasi untuk satu label tabungan tertentu — bisa berisi
/// campuran satuan Rupiah dan Gram dalam satu label yang sama.
class SavingsCategoryDetailScreen extends StatelessWidget {
  final String category;
  const SavingsCategoryDetailScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final items = provider.savingsForCategory(category);
    final totalRp = provider.totalRupiahForSavingsCategory(category);
    final totalGram = provider.totalGramForSavingsCategory(category);

    return Scaffold(
      appBar: AppBar(title: Text(category)),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.goldLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (totalRp != 0)
                  Text('Saldo: ${currencyFormat.format(totalRp)}',
                      style: const TextStyle(
                          color: Color(0xFF8A6417),
                          fontWeight: FontWeight.bold,
                          fontSize: 15)),
                if (totalGram != 0)
                  Padding(
                    padding: EdgeInsets.only(top: totalRp != 0 ? 4 : 0),
                    child: Text('Emas: ${totalGram.toStringAsFixed(2)} gram',
                        style: const TextStyle(
                            color: Color(0xFF8A6417),
                            fontWeight: FontWeight.bold,
                            fontSize: 15)),
                  ),
                if (totalRp == 0 && totalGram == 0)
                  const Text('Belum ada saldo',
                      style: TextStyle(color: Color(0xFF8A6417))),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(
                    child: Text('Belum ada mutasi',
                        style: TextStyle(color: AppColors.textSecondary)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: items.length,
                    itemBuilder: (ctx, i) {
                      final s = items[i];
                      final isDeposit = s.type == SavingsType.deposit;
                      final color = isDeposit ? AppColors.income : AppColors.expense;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: isDeposit
                                  ? AppColors.incomeLight
                                  : AppColors.expenseLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              isDeposit ? Icons.add_rounded : Icons.remove_rounded,
                              color: color,
                              size: 20,
                            ),
                          ),
                          title: Row(
                            children: [
                              Text(isDeposit ? 'Setor' : 'Pengeluaran',
                                  style: const TextStyle(fontWeight: FontWeight.w600)),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.divider,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  s.unit == SavingsUnit.gram ? 'Gram' : 'Rupiah',
                                  style: const TextStyle(
                                      fontSize: 10, color: AppColors.textSecondary),
                                ),
                              ),
                            ],
                          ),
                          subtitle:
                              Text('${s.date.day}/${s.date.month}/${s.date.year}'
                                  '${s.note.isNotEmpty ? ' • ${s.note}' : ''}'),
                          trailing: Text(formatByUnit(s.unit, s.amount),
                              style: TextStyle(
                                  color: color, fontWeight: FontWeight.w700)),
                          onLongPress: () => provider.deleteSavings(s.id!),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Mutasi'),
        onPressed: () =>
            showAddSavingsDialog(context, provider, category: category),
      ),
    );
  }
}

/// Dialog tambah mutasi tabungan untuk satu label yang sudah ada —
/// pilih satuannya (Rupiah atau Gram) untuk mutasi ini.
Future<void> showAddSavingsDialog(
  BuildContext context,
  FinanceProvider provider, {
  required String category,
}) async {
  SavingsType type = SavingsType.deposit;
  SavingsUnit unit = SavingsUnit.rupiah;
  final amountController = TextEditingController();
  final noteController = TextEditingController();

  await showDialog(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(builder: (ctx, setState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Tambah Mutasi — $category'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Satuan',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 6),
                SegmentedButton<SavingsUnit>(
                  segments: const [
                    ButtonSegment(value: SavingsUnit.rupiah, label: Text('Rupiah')),
                    ButtonSegment(value: SavingsUnit.gram, label: Text('Gram (Emas)')),
                  ],
                  selected: {unit},
                  onSelectionChanged: (s) => setState(() {
                    unit = s.first;
                    amountController.clear();
                  }),
                ),
                const SizedBox(height: 12),
                SegmentedButton<SavingsType>(
                  segments: const [
                    ButtonSegment(value: SavingsType.deposit, label: Text('Setor')),
                    ButtonSegment(
                        value: SavingsType.withdraw, label: Text('Pengeluaran')),
                  ],
                  selected: {type},
                  onSelectionChanged: (s) => setState(() => type = s.first),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountController,
                  keyboardType:
                      TextInputType.numberWithOptions(decimal: unit == SavingsUnit.gram),
                  inputFormatters:
                      unit == SavingsUnit.gram ? null : [RupiahInputFormatter()],
                  decoration: InputDecoration(
                      labelText: unit == SavingsUnit.gram
                          ? 'Berat (gram)'
                          : 'Nominal (Rp)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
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
                final amount = unit == SavingsUnit.gram
                    ? (double.tryParse(amountController.text.replaceAll(',', '.')) ?? 0)
                    : parseRupiahInput(amountController.text);
                if (amount <= 0) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                        content: Text(unit == SavingsUnit.gram
                            ? 'Berat (gram) harus diisi'
                            : 'Nominal harus diisi')),
                  );
                  return;
                }

                await provider.addSavings(SavingsModel(
                  category: category,
                  type: type,
                  unit: unit,
                  amount: amount,
                  note: noteController.text.trim(),
                  date: DateTime.now(),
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
