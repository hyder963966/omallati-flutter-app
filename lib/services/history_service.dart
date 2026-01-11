import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/calculation_record.dart';

class HistoryService {
  static const String _historyKey = 'calculation_history';
  static const int _maxRecords = 50;

  Future<List<CalculationRecord>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_historyKey);

    if (jsonString == null) {
      return [];
    }

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((item) => CalculationRecord.fromJson(item as Map<String, dynamic>))
          .toList()
          .reversed
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> addRecord(CalculationRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getHistory();

    // إضافة السجل الجديد في البداية
    history.insert(0, record);

    // الحفاظ على آخر 50 سجل فقط
    if (history.length > _maxRecords) {
      history.removeRange(_maxRecords, history.length);
    }

    final jsonString = jsonEncode(history.map((r) => r.toJson()).toList());
    await prefs.setString(_historyKey, jsonString);
  }

  Future<void> deleteRecord(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getHistory();

    history.removeWhere((record) => record.id == id);

    final jsonString = jsonEncode(history.map((r) => r.toJson()).toList());
    await prefs.setString(_historyKey, jsonString);
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }
}
