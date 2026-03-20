import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../local/offline_queue_db.dart';

class MLSyncManager {
  static const String _syncUrl = 'http://localhost:8000/api/v1/sync'; // Update to backend URL

  static Future<void> syncOfflineEvents() async {
    try {
      final pendingEvents = await OfflineQueueDB.getPendingEvents();
      if (pendingEvents.isEmpty) {
        debugPrint('No pending ML events to sync.');
        return;
      }

      // Convert DB rows to JSON payload
      final payload = pendingEvents.map((row) => {
        'symbol_id': row['symbol_id'],
        'room': row['room'],
        'hour_of_day': row['hour_of_day'],
        'day_of_week': row['day_of_week'],
      }).toList();

      final response = await http.post(
        Uri.parse(_syncUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'events': payload}),
      );

      if (response.statusCode == 200) {
        final idsToDelete = pendingEvents.map((row) => row['id'] as int).toList();
        await OfflineQueueDB.clearEvents(idsToDelete);
        debugPrint('Successfully synced ${idsToDelete.length} events to ML Backend.');
      } else {
        debugPrint('Failed to sync. Status Check: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Sync failed. Will retry later. Error: $e');
    }
  }
}
