/// Utilities for cleaning terminal ANSI/VT100 escape sequences and safely
/// escaping shell arguments.
class AnsiParser {
  AnsiParser._();

  // Matches CSI sequences (\x1b[...letter), OSC sequences (\x1b]...\x07 or ST),
  // and 2-byte ESC sequences.
  static final RegExp _ansiPattern = RegExp(
    r'\x1B(?:\[[0-?]*[ -/]*[@-~]|\][^\x07\x1B]*(?:\x07|\x1B\\)|[@-Z\\-_])',
  );

  static final RegExp _controlCharsPattern = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]');

  /// Strips ANSI escape codes and normalizes carriage returns for clean
  /// verification matching against terminal output.
  static String strip(String input) {
    final withoutAnsi = input.replaceAll(_ansiPattern, '');
    final normalizedNewlines = withoutAnsi.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    return normalizedNewlines.replaceAll(_controlCharsPattern, '');
  }
}

/// Escapes a string using POSIX single-quoting so it cannot trigger shell
/// expansion or command injection when interpolated into remote probe commands.
String shellEscape(String value) {
  return "'${value.replaceAll("'", "'\\''")}'";
}
