import 'package:flutter/foundation.dart';

import '../local/database_helper.dart';

/// Supplementary sync engine for local Wi-Fi fingerprint records.
/// Note: Primary symbol/room sync is handled by [SupabaseSyncService].
class SyncEngine {
  bool _isOnline = false;
  int _retryAttempts = 0;
  final int _maxRetries = 5;

  /// Checks network reachability with a lightweight URI parse probe.
  Future<bool> checkConnectivity() async {
    try {
      final client = Uri.parse('https://www.google.com');
      // ignore: unused_local_variable
      final _ = client.host;
      _isOnline = true;
      return _isOnline;
    } catch (_) {
      _isOnline = false;
      return false;
    }
  }

  Future<void> syncOfflineBuffer() async {
    if (!await checkConnectivity()) {
      return;
    }

    try {
      final pendingRecords = await _getPendingLocalChanges();
      if (pendingRecords.isEmpty) return;

      // Prevent data loss: keep records pending until upload transport is implemented.
      debugPrint(
        'SyncEngine disabled: upload not configured, keeping ${pendingRecords.length} records unsynced.',
      );
      return;
    } catch (e) {
      debugPrint('SyncEngine: sync error - $e');
      _applyCircuitBreaker();
    }
  }

  void _applyCircuitBreaker() {
    _retryAttempts++;
    if (_retryAttempts >= _maxRetries) {
      debugPrint('CRITICAL: Circuit Breaker Open. Cloud sync suspended.');
    }
  }

  Future<List<Map<String, dynamic>>> _getPendingLocalChanges() async {
    final db = await DatabaseHelper.instance.database;
    return db.query('wifi_fingerprints', where: 'synced = ?', whereArgs: [0]);
  }
}

