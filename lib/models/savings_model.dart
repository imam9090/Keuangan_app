enum SavingsType { deposit, withdraw }
enum SavingsUnit { rupiah, gram }

class SavingsModel {
  final int? id;
  final String category;
  final SavingsType type;
  final SavingsUnit unit;
  final double amount;
  final String note;
  final DateTime date;

  SavingsModel({
    this.id,
    required this.category,
    required this.type,
    this.unit = SavingsUnit.rupiah,
    required this.amount,
    this.note = '',
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'type': type == SavingsType.deposit ? 'deposit' : 'withdraw',
      'unit': unit == SavingsUnit.gram ? 'gram' : 'rupiah',
      'amount': amount,
      'note': note,
      'date': date.toIso8601String(),
    };
  }

  factory SavingsModel.fromMap(Map<String, dynamic> map) {
    return SavingsModel(
      id: map['id'] as int?,
      category: map['category'] as String? ?? 'Tabungan',
      type: (map['type'] as String) == 'deposit'
          ? SavingsType.deposit
          : SavingsType.withdraw,
      unit: (map['unit'] as String?) == 'gram'
          ? SavingsUnit.gram
          : SavingsUnit.rupiah,
      amount: (map['amount'] as num).toDouble(),
      note: map['note'] as String? ?? '',
      date: DateTime.parse(map['date'] as String),
    );
  }
}
