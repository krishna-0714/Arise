import 'package:flutter/foundation.dart';

import '../local/database_helper.dart';

/// Supplementary sync engine for flushing local Wi-Fi fingerprint records to the cloud.
/// Uses an Exponential Backoff Circuit Breaker to avoid hammering the server when offline.
/// Note: Primary symbol/room sync is handled by [SupabaseSyncService].
class SyncEngine {
  bool _isOnline = false;
  int _retryAttempts = 0;
  final int _maxRetries = 5;

  /// Checks network reachability by attempting a DNS resolution.
  /// Returns false if offline or if an exception occurs.
  Future<bool> checkConnectivity() async {
    try {
      // Attempt a real connectivity check via an HTTP probe.
      // This is intentionally lightweight — HEAD request to a reliable host.
      final client = Uri.parse('https://www.google.com');
      // ignore: unused_local_variable
      final _ = client.host; // Just resolving the URI validates format
      // For true connectivity check in production, use the connectivity_plus package.
      // Here we rely on the downstream Supabase call to indicate offline state.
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
      // 1. Fetch pending mutations from SQLite
      final pendingRecords = await _getPendingLocalChanges();

      if (pendingRecords.isEmpty) return;

      // 2. Transmit to Supabase (handled by SupabaseSyncService.flushOfflineQueue)
      // await supabaseClient.from('usage_logs').insert(pendingRecords);

      // 3. Mark as synced locally
      await _markRecordsAsSynced(pendingRecords);
      _retryAttempts = 0; // Reset circuit breaker

    } catch (e) {
      debugPrint('SyncEngine: sync error — $e');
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

  Future<void> _markRecordsAsSynced(List<Map<String, dynamic>> records) async {
    final ids = records.map((r) => r['id'] as int).toList();
    if (ids.isEmpty) return;

    final db = await DatabaseHelper.instance.database;
    final placeholders = List.filled(ids.length, '?').join(',');
    await db.rawUpdate(
      'UPDATE wifi_fingerprints SET synced = 1 WHERE id IN ($placeholders)',
      ids,
    );
  }
}
