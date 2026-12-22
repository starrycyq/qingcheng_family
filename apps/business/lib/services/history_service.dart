import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/history_item.dart';

/// 历史记录服务
class HistoryService {
  static const int maxHistoryItems = 100; // 最多保存 100 条

  /// 保存历史记录
  static Future<void> saveHistory(HistoryItem item) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getHistory();

    // 添加到开头
    history.insert(0, item);

    // 限制数量
    if (history.length > maxHistoryItems) {
      history.removeRange(maxHistoryItems, history.length);
    }

    // 保存到本地
    final jsonList = history.map((item) => item.toJson()).toList();
    await prefs.setString(historyStorageKey, jsonEncode(jsonList));
  }

  /// 获取历史记录
  static Future<List<HistoryItem>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(historyStorageKey);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => HistoryItem.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  /// 删除历史记录
  static Future<void> deleteHistory(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getHistory();

    history.removeWhere((item) => item.id == id);

    final jsonList = history.map((item) => item.toJson()).toList();
    await prefs.setString(historyStorageKey, jsonEncode(jsonList));
  }

  /// 清空历史记录
  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(historyStorageKey);
  }

  /// 根据 ID 获取历史记录
  static Future<HistoryItem?> getHistoryById(String id) async {
    final history = await getHistory();
    try {
      return history.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }
}
