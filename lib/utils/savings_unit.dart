import '../models/savings_model.dart';
import 'formatters.dart';

/// Format nominal sesuai satuannya: gram untuk emas, Rupiah untuk lainnya.
String formatByUnit(SavingsUnit unit, double amount) {
  if (unit == SavingsUnit.gram) {
    final formatted =
        amount % 1 == 0 ? amount.toStringAsFixed(0) : amount.toStringAsFixed(2);
    return '$formatted gram';
  }
  return currencyFormat.format(amount);
}

String unitLabel(SavingsUnit unit) =>
    unit == SavingsUnit.gram ? 'Gram (Emas)' : 'Rupiah';
