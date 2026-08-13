import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/finance_provider.dart';
import 'screens/main_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const KeuanganApp());
}

class KeuanganApp extends StatelessWidget {
  const KeuanganApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FinanceProvider(),
      child: MaterialApp(
        title: 'Keuangan Saya',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const MainScreen(),
      ),
    );
  }
}
