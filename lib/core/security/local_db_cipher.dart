import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Provides encryption key logic to secure the local SQLite Database (SQLCipher)
/// following Security Auditor and Database Design principles from GEMINI.md.
class LocalDbCipher {
  static const _storage = FlutterSecureStorage();
  static const _keyName = 'autism_assist_local_encryption_key';

  /// Generates or retrieves a secure 256-bit encryption key for SQLCipher usage.
  /// Uses cryptographically secure random bytes via [Random.secure()].
  static Future<String> getEncryptionKey() async {
    // Attempt to read the existing key from the Secure Enclave / Keystore
    final existingKey = await _storage.read(key: _keyName);
    if (existingKey != null) {
      return existingKey;
    }

    // Generate a cryptographically secure 32-byte (256-bit) random key
    final rng = Random.secure();
    final keyBytes = List<int>.generate(32, (_) => rng.nextInt(256));
    final newKey = base64UrlEncode(keyBytes);

    await _storage.write(key: _keyName, value: newKey);
    return newKey;
  }
}

