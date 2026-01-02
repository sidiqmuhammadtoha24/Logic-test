import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static const String _keyHistory = 'attendance_history';

  // Simpan Data
  static Future<void> saveHistory(List<Map<String, dynamic>> history) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyHistory, jsonEncode(history));
  }

  // Load Data
  static Future<List<Map<String, dynamic>>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? historyString = prefs.getString(_keyHistory);

    if (historyString != null) {
      return List<Map<String, dynamic>>.from(jsonDecode(historyString));
    }
    return [];
  }
}
