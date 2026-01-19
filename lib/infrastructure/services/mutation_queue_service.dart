import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:foodyman/domain/di/dependency_manager.dart';
import 'package:flutter/foundation.dart';

class MutationQueueService {
  static const String _boxName = 'mutation_queue';
  Box get _box => Hive.box(_boxName);

  Future<void> addMutation(String method, String path, dynamic data, Map<String, dynamic>? queryParameters) async {
    final mutation = {
      'method': method,
      'path': path,
      'data': data,
      'queryParameters': queryParameters,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    await _box.add(jsonEncode(mutation));
    debugPrint("Mutation added to queue: $method $path");
  }

  Future<void> syncMutations() async {
    if (_box.isEmpty) return;

    debugPrint("Syncing ${_box.length} mutations...");

    final List<int> keysToDelete = [];
    final Map<dynamic, dynamic> mutations = _box.toMap();

    // Use a copy of entries to avoid issues
    for (final entry in mutations.entries) {
      try {
        final mutation = jsonDecode(entry.value);
        final method = mutation['method'];
        final path = mutation['path'];
        final data = mutation['data'];
        final queryParameters = mutation['queryParameters'];

        final client = dioHttp.client(requireAuth: true);

        await client.request(
          path,
          data: data,
          queryParameters: queryParameters,
          options: Options(method: method),
        );

        debugPrint("Mutation synced: $method $path");
        keysToDelete.add(entry.key);
      } catch (e) {
        debugPrint("Mutation sync failed: $e");
        if (e is DioException) {
           final status = e.response?.statusCode;
           // 4xx errors are client errors (e.g. invalid data), so retrying won't help.
           if (status != null && status >= 400 && status < 500) {
             keysToDelete.add(entry.key);
           }
        }
      }
    }

    await _box.deleteAll(keysToDelete);
  }
}
