import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';

class LocalCacheService {
  static const String _boxName = 'cache';

  Box get _box => Hive.box(_boxName);

  Future<void> put(String key, dynamic value) async {
    // We can store the value directly if it's a primitive or list/map of primitives
    // For complex objects, we might want to store as JSON string
    if (value is Map || value is List) {
       await _box.put(key, jsonEncode(value));
    } else {
       await _box.put(key, value);
    }
  }

  dynamic get(String key) {
    final value = _box.get(key);
    if (value is String) {
      try {
        return jsonDecode(value);
      } catch (e) {
        return value;
      }
    }
    return value;
  }

  bool containsKey(String key) {
    return _box.containsKey(key);
  }

  Future<void> delete(String key) async {
    await _box.delete(key);
  }

  Future<void> clear() async {
    await _box.clear();
  }
}
