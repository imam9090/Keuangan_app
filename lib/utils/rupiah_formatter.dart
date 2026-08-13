import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// TextInputFormatter yang otomatis menambahkan titik pemisah ribuan
/// saat pengguna mengetik nominal (misal ketik "500000" langsung
/// tampil "500.000"). Dipakai di semua input nominal (Rp) di aplikasi.
class RupiahInputFormatter extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat.decimalPattern('id_ID');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    try {
      final digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

      if (digitsOnly.isEmpty) {
        return const TextEditingValue(
          text: '',
          selection: TextSelection.collapsed(offset: 0),
          composing: TextRange.empty,
        );
      }

      final value = int.parse(digitsOnly);
      final newText = _formatter.format(value);

      // composing: TextRange.empty penting untuk keyboard/IME Android lama
      // (terutama Samsung/Xiaomi versi lawas) — kalau composing region
      // dibiarkan aktif sementara teks ditulis ulang, beberapa IME lama
      // bisa kehilangan sinkronisasi dan input jadi tidak tersimpan
      // meskipun terlihat normal di layar.
      return TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length),
        composing: TextRange.empty,
      );
    } catch (_) {
      // Kalau ada input aneh yang gagal diproses, jangan blokir total —
      // kembalikan nilai lama supaya pengguna tetap bisa lanjut mengetik.
      return oldValue;
    }
  }
}

/// Ubah teks nominal berformat "500.000" kembali jadi angka murni 500000
/// untuk disimpan ke database.
double parseRupiahInput(String text) {
  final digitsOnly = text.replaceAll(RegExp(r'[^0-9]'), '');
  if (digitsOnly.isEmpty) return 0;
  return double.tryParse(digitsOnly) ?? 0;
}
