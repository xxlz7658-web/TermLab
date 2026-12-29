import 'package:drift/drift.dart';
import 'package:termlab/core/database/app_database.dart';
import 'package:termlab/core/security/secure_credential_store.dart';
import 'package:termlab/core/ssh/ssh_transport.dart';
import 'package:uuid/uuid.dart';

class PreFlightReport {
  const PreFlightReport({
    required this.osName,
    required this.shellPath,
    required this.isRootUser,
    required this.canWriteLabDir,
    required this.latencyMs,
  });

  final String osName;
  final String shellPath;
  final bool isRootUser;
  final bool canWriteLabDir;
  final int latencyMs;
}

class ServerRepository {
  ServerRepository({
    required this._db,
    required this._credentials,
  });

  final AppDatabase _db;
  final CredentialStore _credentials;
  static const _uuid = Uuid();

  Stream<List<ServerProfile>> watchServers() => _db.watchAllServers();

  Future<ServerProfile?> getServer(String id) => _db.getServerById(id);

  Future<String> saveServer({
    String? existingId,
    required String name,
    required String host,
    required int port,
    required String username,
    required SshAuthMode authMode,
    String? password,
    String? privateKeyPem,
    String? passphrase,
  }) async {
    final id = existingId ?? _uuid.v4();
    final now = DateTime.now();
    final existing = existingId != null ? await _db.getServerById(existingId) : null;

    String? passwordRef = existing?.passwordSecretRef;
    String? sshKeyId = existing?.sshKeyId;

    if (authMode == SshAuthMode.password) {
      if (password != null && password.isNotEmpty) {
        passwordRef = CredentialStore.serverPasswordKey(id);
        await _credentials.write(passwordRef, password);
      }
    } else if (authMode == SshAuthMode.passwordPrompt) {
      if (passwordRef != null) {
        await _credentials.delete(passwordRef);
        passwordRef = null;
      }
    } else if (authMode == SshAuthMode.privateKey) {
      if (privateKeyPem != null && privateKeyPem.trim().isNotEmpty) {
        final keyId = sshKeyId ?? _uuid.v4();
        final privRef = CredentialStore.sshPrivateKey(keyId);
        await _credentials.write(privRef, privateKeyPem.trim());

        String? passRef;
        if (passphrase != null && passphrase.isNotEmpty) {
          passRef = CredentialStore.sshPassphraseKey(keyId);
          await _credentials.write(passRef, passphrase);
        }

        await _db.upsertSshKey(
          SshKeysCompanion(
            id: Value(keyId),
            name: Value('$name 私钥'),
            keyType: Value(_detectKeyType(privateKeyPem)),
            publicKey: const Value(''),
            fingerprint: const Value(''),
            privateKeySecretRef: Value(privRef),
            hasPassphrase: Value(passRef != null),
            passphraseSecretRef: Value(passRef),
            createdAt: Value(now),
          ),
        );
        sshKeyId = keyId;
      }
    }

    await _db.upsertServer(
      ServerProfilesCompanion(
        id: Value(id),
        name: Value(name.trim()),
        host: Value(host.trim()),
        port: Value(port),
        username: Value(username.trim()),
        authType: Value(_authModeToDb(authMode)),
        sshKeyId: Value(sshKeyId),
        passwordSecretRef: Value(passwordRef),
        detectedOs: Value(existing?.detectedOs),
        detectedShell: Value(existing?.detectedShell),
        lastConnectedAt: Value(existing?.lastConnectedAt),
        createdAt: Value(existing?.createdAt ?? now),
        updatedAt: Value(now),
      ),
    );
    return id;
  }

  Future<void> deleteServer(ServerProfile server) async {
    if (server.passwordSecretRef != null) {
      await _credentials.delete(server.passwordSecretRef!);
    }
    if (server.sshKeyId != null) {
      final key = await _db.getSshKeyById(server.sshKeyId!);
      if (key != null) {
        await _credentials.delete(key.privateKeySecretRef);
        if (key.passphraseSecretRef != null) {
          await _credentials.delete(key.passphraseSecretRef!);
        }
        await _db.deleteSshKeyById(key.id);
      }
    }
    await _db.deleteServerById(server.id);
  }

  /// Resolves credentials from secure storage and constructs an [SshConnectionConfig].
  Future<SshConnectionConfig> buildConnectionConfig(
    ServerProfile server, {
    String? promptPasswordOverride,
  }) async {
    final mode = authModeFromDb(server.authType);
    String? password = promptPasswordOverride;
    String? privateKeyPem;
    String? passphrase;

    if (mode == SshAuthMode.password &&
        (password == null || password.isEmpty) &&
        server.passwordSecretRef != null) {
      password = await _credentials.read(server.passwordSecretRef!);
    } else if (mode == SshAuthMode.privateKey && server.sshKeyId != null) {
      final key = await _db.getSshKeyById(server.sshKeyId!);
      if (key != null) {
        privateKeyPem = await _credentials.read(key.privateKeySecretRef);
        if (key.passphraseSecretRef != null) {
          passphrase = await _credentials.read(key.passphraseSecretRef!);
        }
      }
    }

    return SshConnectionConfig(
      host: server.host,
      port: server.port,
      username: server.username,
      authMode: mode,
      password: password,
      privateKeyPem: privateKeyPem,
      passphrase: passphrase,
    );
  }

  /// Runs a non-destructive pre-flight check against an already-connected [transport].
  Future<PreFlightReport> runPreFlight(
    SshTransport transport, {
    String? persistServerId,
  }) async {
    final sw = Stopwatch()..start();
    final res = await transport.exec(
      'printf "UID=%s\\nSHELL=%s\\n" "\$(id -u)" "\${SHELL:-/bin/sh}"; '
      'if [ -f /etc/os-release ]; then grep -m1 "^PRETTY_NAME=" /etc/os-release | cut -d= -f2- | tr -d "\\"" | sed "s/^/OS=/"; else printf "OS=%s\\n" "\$(uname -sr)"; fi; '
      'mkdir -p "\$HOME/.termlab/labs" && test -w "\$HOME/.termlab/labs" && echo "WRITABLE=1" || echo "WRITABLE=0"',
    );
    sw.stop();

    var uid = -1;
    var shellPath = '/bin/sh';
    var osName = 'Linux';
    var writable = false;

    for (final line in res.stdout.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.startsWith('UID=')) {
        uid = int.tryParse(trimmed.substring(4)) ?? -1;
      } else if (trimmed.startsWith('SHELL=')) {
        shellPath = trimmed.substring(6);
      } else if (trimmed.startsWith('OS=')) {
        osName = trimmed.substring(3);
      } else if (trimmed == 'WRITABLE=1') {
        writable = true;
      }
    }

    if (persistServerId != null) {
      await _db.updateServerDetectedInfo(
        id: persistServerId,
        detectedOs: osName,
        detectedShell: shellPath,
        lastConnectedAt: DateTime.now(),
      );
    }

    return PreFlightReport(
      osName: osName,
      shellPath: shellPath,
      isRootUser: uid == 0,
      canWriteLabDir: writable,
      latencyMs: sw.elapsedMilliseconds,
    );
  }

  /// Safely cleans up all TermLab practice files on the connected server.
  Future<bool> cleanupRemoteLabs(SshTransport transport) async {
    final res = await transport.exec('rm -rf "\$HOME/.termlab/labs"');
    return res.isSuccess;
  }

  static SshAuthMode authModeFromDb(String raw) {
    switch (raw) {
      case 'private_key':
        return SshAuthMode.privateKey;
      case 'password_prompt':
        return SshAuthMode.passwordPrompt;
      default:
        return SshAuthMode.password;
    }
  }

  static String _authModeToDb(SshAuthMode mode) {
    switch (mode) {
      case SshAuthMode.privateKey:
        return 'private_key';
      case SshAuthMode.passwordPrompt:
        return 'password_prompt';
      case SshAuthMode.password:
        return 'password';
    }
  }

  static String _detectKeyType(String pem) {
    final upper = pem.toUpperCase();
    if (upper.contains('RSA')) return 'rsa';
    if (upper.contains('EC ')) return 'ecdsa';
    return 'ed25519';
  }
}
