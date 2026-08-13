import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Memetakan nama kategori ke ikon & warna yang relevan, supaya tiap
/// kategori punya identitas visual sendiri alih-alih daftar teks polos.
/// Kategori yang tidak dikenali dapat ikon & warna default yang tetap rapi.
class CategoryStyle {
  final IconData icon;
  final Color color;
  const CategoryStyle(this.icon, this.color);
}

CategoryStyle categoryStyleFor(String category) {
  final key = category.toLowerCase();

  const rules = <List<Object>>[
    // [keyword, icon, color]
    ['makan', Icons.restaurant_rounded, Color(0xFFD9822B)],
    ['jajan', Icons.local_cafe_rounded, Color(0xFFD9822B)],
    ['transport', Icons.directions_car_filled_rounded, Color(0xFF3B7DD8)],
    ['bensin', Icons.local_gas_station_rounded, Color(0xFF3B7DD8)],
    ['ojek', Icons.two_wheeler_rounded, Color(0xFF3B7DD8)],
    ['belanja', Icons.shopping_bag_rounded, Color(0xFFB25FC7)],
    ['listrik', Icons.bolt_rounded, Color(0xFFD9A441)],
    ['air', Icons.water_drop_rounded, Color(0xFF2E9AC7)],
    ['internet', Icons.wifi_rounded, Color(0xFF2E9AC7)],
    ['pulsa', Icons.smartphone_rounded, Color(0xFF2E9AC7)],
    ['sewa', Icons.house_rounded, Color(0xFF8A6A4E)],
    ['kos', Icons.house_rounded, Color(0xFF8A6A4E)],
    ['kesehatan', Icons.local_hospital_rounded, Color(0xFFD8474A)],
    ['obat', Icons.medication_rounded, Color(0xFFD8474A)],
    ['pendidikan', Icons.school_rounded, Color(0xFF3B7DD8)],
    ['sekolah', Icons.school_rounded, Color(0xFF3B7DD8)],
    ['hiburan', Icons.movie_rounded, Color(0xFFB25FC7)],
    ['langganan', Icons.subscriptions_rounded, Color(0xFFB25FC7)],
    ['gaji', Icons.payments_rounded, AppColors.income],
    ['darurat', Icons.warning_amber_rounded, AppColors.expense],
    ['servis', Icons.build_rounded, AppColors.expense],
    ['mendadak', Icons.warning_amber_rounded, AppColors.expense],
  ];

  for (final rule in rules) {
    if (key.contains(rule[0] as String)) {
      return CategoryStyle(rule[1] as IconData, rule[2] as Color);
    }
  }

  return const CategoryStyle(Icons.category_rounded, AppColors.primary);
}
