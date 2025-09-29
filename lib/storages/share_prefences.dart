import 'dart:convert';

import 'package:defender/storages/models/base_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesService {
  static SharedPreferences? _prefs;
  
  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }
  
  static Future<String?> getString(String key) async {
    await init();
    return _prefs!.getString(key);
  }
  
  static Future<void> setString(String key, String value) async {
    await init();
    await _prefs!.setString(key, value);
  }
  
  static Future<int?> getInt(String key) async {
    await init();
    return _prefs!.getInt(key);
  }
  
  static Future<void> setInt(String key, int value) async {
    await init();
    await _prefs!.setInt(key, value);
  }
  
  static Future<bool?> getBool(String key) async {
    await init();
    return _prefs!.getBool(key);
  }
  
  static Future<void> setBool(String key, bool value) async {
    await init();
    await _prefs!.setBool(key, value);
  }
  
  static Future<void> remove(String key) async {
    await init();
    await _prefs!.remove(key);
  }
  
  static Future<void> clear() async {
    await init();
    await _prefs!.clear();
  }
}

class SharedPreferencesManager<T extends BaseModel> {
  final String key;
  final T Function(Map<String, dynamic>) fromJson;

  final Map<String, dynamic> Function(T data) toJson;

  SharedPreferencesManager({
    required this.key,
    required this.fromJson,
    required this.toJson,
  });

  Future<void> save(T data) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(data.toJson());
    await prefs.setString(key, jsonString);
  }

  Future<T?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(key);
    if (jsonString == null) return null;
    final jsonMap = jsonDecode(jsonString);
    return fromJson(jsonMap);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  Future<bool> exists() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(key);
  }

  Future<void> saveList(List<T> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = items.map((e) => toJson(e)).toList();
    await prefs.setString(key, jsonEncode(jsonList));
  }

  Future<List<T>> loadList() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(key);
    if (jsonString == null) return [];
    final List<dynamic> decoded = jsonDecode(jsonString);
    return decoded.map((e) => fromJson(Map<String, dynamic>.from(e))).toList();
  }
}
