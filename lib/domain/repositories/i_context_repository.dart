import 'package:wifi_scan/wifi_scan.dart';
import '../models/wifi_fingerprint_model.dart';
import 'package:flutter/foundation.dart';
import '../../data/api/ai_api_client.dart';
import '../../data/local/database_helper.dart';

abstract class IContextRepository {
  Future<String?> determineCurrentRoom(List<WifiFingerprintModel> fingerprints);
  Future<void> saveRoomFingerprints(String roomId, List<WifiFingerprintModel> fingerprints);
  Future<List<WifiFingerprintModel>> scanWifiNetworks();
}

class ContextRepositoryImpl implements IContextRepository {
  final AiApiClient _apiClient;

  ContextRepositoryImpl({AiApiClient? apiClient}) 
    : _apiClient = apiClient ?? AiApiClient();

  @override
  Future<String?> determineCurrentRoom(List<WifiFingerprintModel> fingerprints) async {
    if (fingerprints.isEmpty) return null;
    
    // Connect to the actual Python backend to resolve the room heuristic
    final room = await _apiClient.analyzeRoomContext(fingerprints);
    
    // Offline fallback logic would go here if `room` is null
    return room ?? "Unknown Context";
  }

  @override
  Future<void> saveRoomFingerprints(String roomId, List<WifiFingerprintModel> fingerprints) async {
    if (fingerprints.isEmpty) return;

    final db = await DatabaseHelper.instance.database;
    await db.transaction((txn) async {
      for (final fp in fingerprints) {
        if (fp.bssid.isEmpty) continue;
        await txn.insert('wifi_fingerprints', {
          'bssid': fp.bssid,
          'ssid': fp.ssid,
          'level': fp.level,
          'frequency': fp.frequency,
          'room_id': roomId,
          'timestamp': fp.timestamp,
          'synced': 0,
        });
      }
    });
  }

  @override
  Future<List<WifiFingerprintModel>> scanWifiNetworks() async {
    try {
      final canStartScan = await WiFiScan.instance.canStartScan(askPermissions: true);
      if (canStartScan == CanStartScan.yes) {
        await WiFiScan.instance.startScan();
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }

      final canGetResults = await WiFiScan.instance.canGetScannedResults(askPermissions: true);
      if (canGetResults != CanGetScannedResults.yes) {
        debugPrint("Cannot get Wi-Fi scan results: $canGetResults");
        return [];
      }

      final List<WiFiAccessPoint> networks = await WiFiScan.instance.getScannedResults();
      final int currentTimestamp = DateTime.now().millisecondsSinceEpoch;

      final fingerprints = networks
          .where((network) => network.bssid.isNotEmpty)
          .map(
            (network) => WifiFingerprintModel(
              bssid: network.bssid,
              ssid: network.ssid.isEmpty ? 'Unknown' : network.ssid,
              level: network.level,
              frequency: network.frequency,
              timestamp: currentTimestamp,
            ),
          )
          .toList();

      return fingerprints;

    } catch (e) {
      debugPrint("Hardware Error Scanning Wi-Fi: $e");
      return [];
    }
  }
}
