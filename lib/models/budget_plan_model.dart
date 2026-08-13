class BudgetPlanModel {
  final int? id;
  final int month; // 1-12
  final int year;
  final String category;
  final double plannedAmount;

  BudgetPlanModel({
    this.id,
    required this.month,
    required this.year,
    required this.category,
    required this.plannedAmount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'month': month,
      'year': year,
      'category': category,
      'plannedAmount': plannedAmount,
    };
  }

  factory BudgetPlanModel.fromMap(Map<String, dynamic> map) {
    return BudgetPlanModel(
      id: map['id'] as int?,
      month: map['month'] as int,
      year: map['year'] as int,
      category: map['category'] as String,
      plannedAmount: (map['plannedAmount'] as num).toDouble(),
    );
  }
}
