import '../models/wifi_fingerprint_model.dart';

abstract class IContextRepository {
  Future<String?> determineCurrentRoom(List<WifiFingerprintModel> fingerprints);
  Future<void> saveRoomFingerprints(
      String roomId, List<WifiFingerprintModel> fingerprints);
  Future<List<WifiFingerprintModel>> scanWifiNetworks();
}
