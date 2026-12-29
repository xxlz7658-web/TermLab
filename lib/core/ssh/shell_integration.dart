import 'dart:convert';

import 'package:termlab/core/utils/ansi_parser.dart';

/// Structured event emitted when the remote shell finishes executing a command
/// and prints the TermLab OSC 633 integration sequence.
class CommandFinishedEvent {
  const CommandFinishedEvent({
    required this.exitCode,
    required this.cwd,
    required this.command,
    required this.cleanOutput,
  });

  final int exitCode;
  final String cwd;
  final String command;
  final String cleanOutput;

  @override
  String toString() =>
      'CommandFinishedEvent(exitCode: $exitCode, cwd: $cwd, command: $command)';
}

/// Result of feeding a raw PTY chunk into [ShellIntegrationParser].
class ShellParseResult {
  const ShellParseResult({
    required this.displayOutput,
    required this.events,
    this.readySignalReceived = false,
  });

  /// Output safe to render directly in xterm (with custom OSC 633 markers removed).
  final String displayOutput;

  /// Zero or more command completion events detected in this chunk.
  final List<CommandFinishedEvent> events;

  /// True when the init script's `READY` sentinel was received in this chunk.
  final bool readySignalReceived;
}

/// Parses TermLab's custom OSC 633 shell integration sequence:
///   `\x1b]633;D;<exit_code>;<base64_cwd>;<base64_cmd>\x07`
///
/// Handles arbitrary TCP chunk splits (e.g. when an OSC sequence arrives across
/// multiple socket frames) and accumulates per-command output buffers.
class ShellIntegrationParser {
  static const String _oscStart = '\x1b]633;';
  static const String _bel = '\x07';

  String _pendingOsc = '';
  bool _suppressUntilReady = false;
  final StringBuffer _currentCommandOutput = StringBuffer();

  /// Suppresses all login banners, MOTD, and init-script echo until the
  /// `OSC 633;READY` sentinel emitted at the end of [buildInitScript] arrives.
  void expectReadySignal() {
    _suppressUntilReady = true;
    _pendingOsc = '';
    _currentCommandOutput.clear();
  }

  /// Stops suppressing output (used as a safety fallback if a non-standard
  /// remote shell never emits the `READY` sentinel).
  void stopSuppressing() {
    _suppressUntilReady = false;
  }

  /// Generates the shell initialization command sent silently after opening a
  /// PTY shell to enable OSC 633 reporting and a compact mobile-friendly prompt.
  static String buildInitScript(String labAbsoluteOrRelativeDir) {
    final escapedDir = shellEscape(labAbsoluteOrRelativeDir);
    // Uses base64 -w0 when GNU coreutils is present, falling back to tr -d '\n'
    // for BusyBox/Alpine/macOS compatibility.
    return [
      'export LANG=\${LANG:-C.UTF-8}',
      'mkdir -p $escapedDir && cd $escapedDir',
      '__termlab_b64() { printf "%s" "\$1" | base64 | tr -d "\\r\\n"; }',
      '__termlab_prompt() { local ec=\$?; local last_cmd=""; if [ -n "\$BASH_VERSION" ]; then last_cmd=\$(fc -ln -1 2>/dev/null | sed "s/^[[:space:]]*//"); fi; local cwd_b64=\$(__termlab_b64 "\$PWD"); local cmd_b64=\$(__termlab_b64 "\$last_cmd"); printf "\\033]633;D;%s;%s;%s\\007" "\$ec" "\$cwd_b64" "\$cmd_b64"; }',
      'if [ -n "\$BASH_VERSION" ]; then PROMPT_COMMAND="__termlab_prompt"; export PS1="\\[\\e[32m\\]termlab\\[\\e[0m\\]:\\W\\\$ "; fi',
      'if [ -n "\$ZSH_VERSION" ]; then precmd_functions+=(__termlab_prompt); export PROMPT="%F{green}termlab%f:%1~%# "; fi',
      'printf "\\033]633;READY\\007"',
    ].join('; ');
  }

  /// Processes a raw UTF-8 decoded chunk from the remote PTY.
  ShellParseResult feed(String chunk) {
    final combined = _pendingOsc + chunk;
    _pendingOsc = '';

    final displayBuf = StringBuffer();
    final events = <CommandFinishedEvent>[];
    var readySignalReceived = false;

    var cursor = 0;
    while (cursor < combined.length) {
      final oscIdx = combined.indexOf(_oscStart, cursor);
      if (oscIdx == -1) {
        // Check if the tail could be an incomplete prefix of `\x1b]633;`.
        final tailStart = _findPartialOscPrefixStart(combined, cursor);
        if (tailStart != -1) {
          if (!_suppressUntilReady) {
            final safePart = combined.substring(cursor, tailStart);
            displayBuf.write(safePart);
            _currentCommandOutput.write(safePart);
          }
          _pendingOsc = combined.substring(tailStart);
          break;
        }
        if (!_suppressUntilReady) {
          final rest = combined.substring(cursor);
          displayBuf.write(rest);
          _currentCommandOutput.write(rest);
        }
        break;
      }

      // Append normal text before OSC sequence.
      if (oscIdx > cursor && !_suppressUntilReady) {
        final normal = combined.substring(cursor, oscIdx);
        displayBuf.write(normal);
        _currentCommandOutput.write(normal);
      }

      // Find terminating BEL (\x07).
      final endIdx = combined.indexOf(_bel, oscIdx + _oscStart.length);
      if (endIdx == -1) {
        // Sequence is split across chunks; buffer until next chunk arrives.
        _pendingOsc = combined.substring(oscIdx);
        break;
      }

      final payload = combined.substring(oscIdx + _oscStart.length, endIdx);
      if (payload == 'READY') {
        _suppressUntilReady = false;
        readySignalReceived = true;
        displayBuf.clear();
        _currentCommandOutput.clear();
      } else if (!_suppressUntilReady) {
        final event = _parsePayload(payload);
        if (event != null) {
          events.add(event);
        }
      }

      cursor = endIdx + 1;
    }

    return ShellParseResult(
      displayOutput: displayBuf.toString(),
      events: events,
      readySignalReceived: readySignalReceived,
    );
  }

  /// Clears buffered output (e.g. when starting a new step or resetting).
  void resetOutputBuffer() {
    _currentCommandOutput.clear();
  }

  CommandFinishedEvent? _parsePayload(String payload) {
    final parts = payload.split(';');
    if (parts.length < 3 || parts[0] != 'D') {
      return null;
    }

    final exitCode = int.tryParse(parts[1]) ?? 0;
    final cwd = _safeBase64Decode(parts[2]);
    final cmd = parts.length >= 4 ? _safeBase64Decode(parts[3]) : '';
    final cleanOutput = AnsiParser.strip(_currentCommandOutput.toString()).trim();
    _currentCommandOutput.clear();

    return CommandFinishedEvent(
      exitCode: exitCode,
      cwd: cwd,
      command: cmd.trim(),
      cleanOutput: cleanOutput,
    );
  }

  String _safeBase64Decode(String value) {
    if (value.isEmpty) return '';
    try {
      final normalized = base64.normalize(value.trim());
      return utf8.decode(base64.decode(normalized), allowMalformed: true);
    } catch (_) {
      return value;
    }
  }

  int _findPartialOscPrefixStart(String text, int startFrom) {
    final maxCheck = _oscStart.length - 1;
    final checkStart =
        text.length - maxCheck > startFrom ? text.length - maxCheck : startFrom;
    for (var i = checkStart; i < text.length; i++) {
      final suffix = text.substring(i);
      if (_oscStart.startsWith(suffix)) {
        return i;
      }
    }
    return -1;
  }
}
