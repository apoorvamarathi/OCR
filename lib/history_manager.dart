// history_manager.dart
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'item.dart';

class HistoryManager {
  static final HistoryManager _instance = HistoryManager._internal();
  factory HistoryManager() => _instance;
  HistoryManager._internal();

  static const String _scanHistoryKey = 'scanHistory';

  Future<void> saveScan(ScanItem item) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> history = prefs.getStringList(_scanHistoryKey) ?? [];
    
    // Convert the new item to JSON string
    final String itemJson = item.toJson().toString();
    history.add(itemJson);
    
    await prefs.setStringList(_scanHistoryKey, history);
  }

  Future<List<ScanItem>> getScans() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? history = prefs.getStringList(_scanHistoryKey);
    
    if (history == null) {
      return [];
    }
    
    return history.map((jsonString) {
      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      return ScanItem.fromJson(jsonMap);
    }).toList();
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_scanHistoryKey);
  }

  Future<void> removeScan(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> history = prefs.getStringList(_scanHistoryKey) ?? [];
    
    history.removeWhere((jsonString) {
      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      return jsonMap['id'] == id;
    });
    
    await prefs.setStringList(_scanHistoryKey, history);
  }
}