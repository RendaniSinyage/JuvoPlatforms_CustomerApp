import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:foodyman/domain/di/dependency_manager.dart';
import 'package:flutter/foundation.dart';

class SyncManager {
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  void start() {
    _subscription = connectivityService.onConnectivityChanged.listen((results) {
      // If we have any connection that is not 'none'
      if (results.any((element) => element != ConnectivityResult.none)) {
        _onOnline();
      }
    });
  }

  void _onOnline() async {
    debugPrint('==> Device is online. Syncing data...');

    // Sync Mutations
    await mutationQueueService.syncMutations();

    // Refresh Cart
    // We ignore the result, just triggering the fetch will update the cache if successful
    await cartRepository.getCart();
  }

  void dispose() {
    _subscription?.cancel();
  }
}
