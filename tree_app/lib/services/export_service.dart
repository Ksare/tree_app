import 'dart:convert';
import 'package:file_picker/file_picker.dart';

// Conditional import: uses web implementation in browser, mobile otherwise
import 'export_service_mobile.dart'
    if (dart.library.js_interop) 'export_service_web.dart';

class ExportService {
  /// Export all app data.
  /// Web   → triggers browser file download.
  /// Mobile → opens system share sheet.
  static Future<bool> exportData(Map<String, dynamic> data) async {
    try {
      final json = const JsonEncoder.withIndent('  ').convert(data);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename = 'tree_habit_backup_$timestamp.json';
      return await exportDataPlatform(json, filename);
    } catch (_) {
      return false;
    }
  }

  /// Pick a .json backup file and return parsed data, or null on cancel/error.
  static Future<Map<String, dynamic>?> importData() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return null;

      final bytes = result.files.first.bytes;
      if (bytes == null) return null;

      final json = utf8.decode(bytes);
      final decoded = jsonDecode(json);
      if (decoded is! Map<String, dynamic>) return null;
      return decoded;
    } catch (_) {
      return null;
    }
  }
}
