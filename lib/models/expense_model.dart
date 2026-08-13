class ExpenseModel {
  final int? id;
  final String category;
  final double amount;
  final String note;
  final DateTime date;

  ExpenseModel({
    this.id,
    required this.category,
    required this.amount,
    this.note = '',
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'amount': amount,
      'note': note,
      'date': date.toIso8601String(),
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] as int?,
      category: map['category'] as String,
      amount: (map['amount'] as num).toDouble(),
      note: map['note'] as String? ?? '',
      date: DateTime.parse(map['date'] as String),
    );
  }
}
