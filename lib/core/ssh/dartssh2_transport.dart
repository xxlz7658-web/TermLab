import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dartssh2/dartssh2.dart';
import 'package:termlab/core/ssh/ssh_transport.dart';

/// Callback abstraction for looking up and persisting known host fingerprints.
abstract class KnownHostStore {
  Future<({String keyType, String fingerprintSha256})?> find(String hostPort);
  Future<void> trust({
    required String hostPort,
    required String keyType,
    required String fingerprintSha256,
  });
}

class _DartSsh2ShellSession implements SshShellSession {
  _DartSsh2ShellSession(this._session);

  final SSHSession _session;

  @override
  Stream<Uint8List> get stdout => _session.stdout;

  @override
  Stream<Uint8List> get stderr => _session.stderr;

  @override
  Future<void> get done => _session.done;

  @override
  void write(Uint8List data) => _session.write(data);

  @override
  void writeString(String text) => _session.write(Uint8List.fromList(utf8.encode(text)));

  @override
  void resize(int cols, int rows) {
    if (cols > 0 && rows > 0) {
      _session.resizeTerminal(cols, rows);
    }
  }

  @override
  Future<void> close() async {
    _session.close();
  }
}

/// Production [SshTransport] backed by `dartssh2` supporting dual-channel
/// Interactive PTY + Silent Exec and TOFU SHA-256 host key verification.
class DartSsh2Transport implements SshTransport {
  DartSsh2Transport({this._knownHostStore});

  final KnownHostStore? _knownHostStore;

  SSHClient? _client;
  SSHSocket? _socket;
  bool _connected = false;

  @override
  bool get isConnected => _connected && _client != null;

  @override
  Future<void> connect(
    SshConnectionConfig config, {
    HostKeyPromptCallback? onHostKeyPrompt,
  }) async {
    await disconnect();

    final socket = await SSHSocket.connect(
      config.host,
      config.port,
      timeout: config.connectTimeout,
    );
    _socket = socket;

    List<SSHKeyPair>? identities;
    if (config.authMode == SshAuthMode.privateKey) {
      final pem = config.privateKeyPem;
      if (pem == null || pem.trim().isEmpty) {
        await socket.close();
        throw StateError('私钥内容为空，请重新选择或导入 SSH 私钥。');
      }
      identities = SSHKeyPair.fromPem(
        pem,
        config.passphrase?.isNotEmpty == true ? config.passphrase : null,
      );
    }

    final client = SSHClient(
      socket,
      username: config.username,
      identities: identities,
      onPasswordRequest: config.authMode != SshAuthMode.privateKey
          ? () => config.password ?? ''
          : null,
      keepAliveInterval: config.keepAliveInterval,
      handshakeTimeout: config.connectTimeout,
      authTimeout: config.connectTimeout,
      onVerifyHostKeyBlob: (type, fingerprint, hostKeyBlob) async {
        return _verifyHostKey(
          hostPort: config.hostPort,
          keyType: type,
          hostKeyBlob: hostKeyBlob,
          onHostKeyPrompt: onHostKeyPrompt,
        );
      },
    );

    try {
      await client.authenticated;
      _client = client;
      _connected = true;
      unawaited(
        client.done.whenComplete(() {
          _connected = false;
        }),
      );
    } catch (e) {
      await client.close();
      await socket.close();
      _client = null;
      _socket = null;
      _connected = false;
      rethrow;
    }
  }

  Future<bool> _verifyHostKey({
    required String hostPort,
    required String keyType,
    required Uint8List hostKeyBlob,
    HostKeyPromptCallback? onHostKeyPrompt,
  }) async {
    final digest = sha256.convert(hostKeyBlob);
    final fp = 'SHA256:${base64Encode(digest.bytes).replaceAll('=', '')}';

    final store = _knownHostStore;
    if (store == null) {
      if (onHostKeyPrompt == null) return true;
      return onHostKeyPrompt(
        HostKeyVerificationRequest(
          hostPort: hostPort,
          keyType: keyType,
          fingerprintSha256: fp,
          status: HostKeyCheckStatus.unknown,
        ),
      );
    }

    final existing = await store.find(hostPort);
    if (existing != null && existing.fingerprintSha256 == fp) {
      return true;
    }

    final status = existing == null
        ? HostKeyCheckStatus.unknown
        : HostKeyCheckStatus.mismatch;

    if (onHostKeyPrompt == null) {
      // Never auto-trust a mismatched host key when no interactive prompt is attached.
      if (status == HostKeyCheckStatus.mismatch) return false;
      await store.trust(
        hostPort: hostPort,
        keyType: keyType,
        fingerprintSha256: fp,
      );
      return true;
    }

    final accepted = await onHostKeyPrompt(
      HostKeyVerificationRequest(
        hostPort: hostPort,
        keyType: keyType,
        fingerprintSha256: fp,
        status: status,
        previousFingerprintSha256: existing?.fingerprintSha256,
      ),
    );
    if (accepted) {
      await store.trust(
        hostPort: hostPort,
        keyType: keyType,
        fingerprintSha256: fp,
      );
    }
    return accepted;
  }

  @override
  Future<SshShellSession> openShell({
    int cols = 80,
    int rows = 24,
    String terminalType = 'xterm-256color',
  }) async {
    final client = _requireClient();
    final session = await client.shell(
      pty: SSHPtyConfig(
        type: terminalType,
        width: cols,
        height: rows,
      ),
    );
    return _DartSsh2ShellSession(session);
  }

  @override
  Future<SshExecResult> exec(
    String command, {
    Duration timeout = const Duration(seconds: 8),
  }) async {
    final client = _requireClient();
    final result = await client.runWithResult(command).timeout(timeout);
    return SshExecResult(
      exitCode: result.exitCode ?? 0,
      stdout: utf8.decode(result.stdout, allowMalformed: true),
      stderr: utf8.decode(result.stderr, allowMalformed: true),
    );
  }

  @override
  Future<bool> ping({Duration timeout = const Duration(seconds: 3)}) async {
    if (!isConnected) return false;
    try {
      final result = await exec('true', timeout: timeout);
      return result.isSuccess;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
    final client = _client;
    final socket = _socket;
    _client = null;
    _socket = null;
    if (client != null) {
      await client.close();
    }
    if (socket != null) {
      await socket.close();
    }
  }

  SSHClient _requireClient() {
    final client = _client;
    if (client == null || !_connected) {
      throw StateError('SSH 尚未连接，请先连接服务器。');
    }
    return client;
  }
}
