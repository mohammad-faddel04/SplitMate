import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class GroupStorage {
  static const String _key = "groups_list";

  /// Load all groups
  static Future<List<Map<String, dynamic>>> getGroups() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);

    if (raw == null || raw.isEmpty) return [];

    try {
      final List decoded = jsonDecode(raw);
      return decoded.map((g) => Map<String, dynamic>.from(g)).toList();
    } catch (e) {
      // corrupted data → reset
      return [];
    }
  }

  /// Save the entire list of groups
  static Future<void> _saveAll(List<Map<String, dynamic>> groups) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(groups));
  }

  /// Add a new group
  static Future<void> addGroup(Map<String, dynamic> group) async {
    final List<Map<String, dynamic>> all = await getGroups();
    all.add(group);
    await _saveAll(all);
  }

  /// Update an existing group by ID
  static Future<void> updateGroup(
    String id,
    Map<String, dynamic> updated,
  ) async {
    final List<Map<String, dynamic>> all = await getGroups();

    for (int i = 0; i < all.length; i++) {
      if (all[i]["id"] == id) {
        all[i] = updated;
        break;
      }
    }

    await _saveAll(all);
  }

  /// Delete a group by ID
  static Future<void> deleteGroup(String id) async {
    final List<Map<String, dynamic>> all = await getGroups();
    all.removeWhere((g) => g["id"] == id);
    await _saveAll(all);
  }
}
