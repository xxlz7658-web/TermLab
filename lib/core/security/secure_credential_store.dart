import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Abstraction over platform-encrypted credential storage (iOS Keychain /
/// Android Keystore) so credentials never touch SQLite or plaintext files.
abstract class CredentialStore {
  Future<void> write(String key, String value);
  Future<String?> read(String key);
  Future<void> delete(String key);

  static String serverPasswordKey(String serverId) =>
      'termlab.v1.server.$serverId.password';

  static String sshPrivateKey(String keyId) =>
      'termlab.v1.sshkey.$keyId.private';

  static String sshPassphraseKey(String keyId) =>
      'termlab.v1.sshkey.$keyId.passphrase';
}

class SecureCredentialStore implements CredentialStore {
  SecureCredentialStore({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
              aOptions: AndroidOptions(),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// In-memory credential store for unit and widget tests.
class InMemoryCredentialStore implements CredentialStore {
  final Map<String, String> _map = {};

  @override
  Future<void> write(String key, String value) async {
    _map[key] = value;
  }

  @override
  Future<String?> read(String key) async => _map[key];

  @override
  Future<void> delete(String key) async {
    _map.remove(key);
  }
}
