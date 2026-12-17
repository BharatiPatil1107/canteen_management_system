import 'package:flutter/services.dart';

class CsvExporter {
  CsvExporter._();

  static String escape(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      final escaped = value.replaceAll('"', '""');
      return '"$escaped"';
    }
    return value;
  }

  static String buildCsv(List<List<String>> rows) {
    return rows.map((row) => row.map(escape).join(',')).join('\n');
  }

  static Future<void> copyToClipboard(String csvContent) async {
    await Clipboard.setData(ClipboardData(text: csvContent));
  }
}
