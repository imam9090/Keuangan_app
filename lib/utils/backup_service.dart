import 'dart:convert';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

/// Bungkus data backup dengan metadata (versi & waktu backup dibuat).
Map<String, dynamic> wrapBackupData(Map<String, dynamic> data) {
  return {
    'app': 'keuangan_app',
    'backupVersion': 1,
    'exportedAt': DateTime.now().toIso8601String(),
    'data': data,
  };
}

/// Tulis data backup ke file JSON di folder sementara, siap dibagikan.
Future<File> writeBackupFile(Map<String, dynamic> wrappedData) async {
  final dir = await getTemporaryDirectory();
  final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
  final file = File('${dir.path}/backup_keuangan_$timestamp.json');
  await file.writeAsString(jsonEncode(wrappedData));
  return file;
}

/// Baca dan parse file backup JSON yang dipilih pengguna.
/// Melempar Exception dengan pesan jelas kalau formatnya tidak valid.
Future<Map<String, dynamic>> readBackupFile(File file) async {
  final content = await file.readAsString();
  final decoded = jsonDecode(content);

  if (decoded is! Map<String, dynamic> ||
      decoded['app'] != 'keuangan_app' ||
      decoded['data'] is! Map) {
    throw Exception('File ini bukan file backup Keuangan Saya yang valid.');
  }

  return Map<String, dynamic>.from(decoded['data'] as Map);
}
