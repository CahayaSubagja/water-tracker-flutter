import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/drink_entry.dart';

class DrinkStorage {
  static const String _key = 'drink_entries';

  Future<List<DrinkEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];

    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((item) => DrinkEntry.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> save(List<DrinkEntry> drinks) async {
    final prefs = await SharedPreferences.getInstance();
    final data = drinks.map((drink) => drink.toJson()).toList();
    final saved = await prefs.setString(_key, jsonEncode(data));
    if (!saved) throw Exception('Could not save drinks');
  }
}
