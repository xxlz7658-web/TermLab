import 'dart:async';
import 'dart:typed_data';

enum SshAuthMode {
  password,
  privateKey,
  passwordPrompt,
}

class SshConnectionConfig {
  const SshConnectionConfig({
    required this.host,
    required this.port,
    required this.username,
    required this.authMode,
    this.password,
    this.privateKeyPem,
    this.passphrase,
    this.connectTimeout = const Duration(seconds: 10),
    this.keepAliveInterval = const Duration(seconds: 15),
  });

  final String host;
  final int port;
  final String username;
  final SshAuthMode authMode;
  final String? password;
  final String? privateKeyPem;
  final String? passphrase;
  final Duration connectTimeout;
  final Duration keepAliveInterval;

  String get hostPort => '$host:$port';
}

enum HostKeyCheckStatus {
  /// Host key matches locally stored known_hosts entry.
  matched,

  /// First time connecting to this host:port (TOFU).
  unknown,

  /// WARNING: Host key differs from previously trusted fingerprint.
  mismatch,
}

class HostKeyVerificationRequest {
  const HostKeyVerificationRequest({
    required this.hostPort,
    required this.keyType,
    required this.fingerprintSha256,
    required this.status,
    this.previousFingerprintSha256,
  });

  final String hostPort;
  final String keyType;
  final String fingerprintSha256;
  final HostKeyCheckStatus status;
  final String? previousFingerprintSha256;
}

typedef HostKeyPromptCallback = Future<bool> Function(
  HostKeyVerificationRequest request,
);

/// Result of executing a silent background command over SSH Exec channel.
class SshExecResult {
  const SshExecResult({
    required this.exitCode,
    required this.stdout,
    required this.stderr,
  });

  final int exitCode;
  final String stdout;
  final String stderr;

  bool get isSuccess => exitCode == 0;
}

/// Interactive PTY shell handle bound to the terminal view.
abstract class SshShellSession {
  Stream<Uint8List> get stdout;
  Stream<Uint8List> get stderr;
  Future<void> get done;

  void write(Uint8List data);
  void writeString(String text);
  void resize(int cols, int rows);
  Future<void> close();
}

/// Abstract dual-channel SSH transport interface.
///
/// Channel 1: [openShell] opens an interactive PTY shell for the learner.
/// Channel 2: [exec] runs silent background commands for lab setup, verification
/// probes, and effect visualization snapshots without polluting the PTY.
abstract class SshTransport {
  bool get isConnected;

  Future<void> connect(
    SshConnectionConfig config, {
    HostKeyPromptCallback? onHostKeyPrompt,
  });

  Future<SshShellSession> openShell({
    int cols = 80,
    int rows = 24,
    String terminalType = 'xterm-256color',
  });

  Future<SshExecResult> exec(
    String command, {
    Duration timeout = const Duration(seconds: 8),
  });

  Future<bool> ping({Duration timeout = const Duration(seconds: 3)});

  Future<void> disconnect();
}
