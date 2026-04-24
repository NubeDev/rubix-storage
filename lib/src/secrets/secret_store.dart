import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wraps flutter_secure_storage with namespaced key helpers.
///
/// Platform backends:
///   Android → EncryptedSharedPreferences
///   iOS     → Keychain
///   Linux   → libsecret  (requires libsecret-1-dev on the host)
///   Windows → Windows Credential Manager
///
/// Never store auth tokens or passwords in Isar — always use this.
class SecretStore {
  SecretStore._();
  static final SecretStore instance = SecretStore._();

  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    lOptions: LinuxOptions(),
    wOptions: WindowsOptions(),
  );

  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> delete(String key) => _storage.delete(key: key);

  Future<bool> containsKey(String key) => _storage.containsKey(key: key);

  // ---------------------------------------------------------------------------
  // Namespaced helpers — add new domains here as the app grows
  // ---------------------------------------------------------------------------

  Future<void> writeServerToken(int serverId, String token) =>
      write('server:$serverId:token', token);

  Future<String?> readServerToken(int serverId) =>
      read('server:$serverId:token');

  Future<void> deleteServerToken(int serverId) =>
      delete('server:$serverId:token');
}
