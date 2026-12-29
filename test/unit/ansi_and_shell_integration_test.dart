import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:termlab/core/ssh/shell_integration.dart';
import 'package:termlab/core/utils/ansi_parser.dart';

void main() {
  group('AnsiParser & shellEscape', () {
    test('strips ANSI color and cursor sequences cleanly', () {
      const raw = '\x1b[32mhello\x1b[0m \x1b[1;34mworld\x1b[0m\r\nline2';
      expect(AnsiParser.strip(raw), 'hello world\nline2');
    });

    test('escapes single quotes safely for POSIX shells', () {
      expect(shellEscape("/home/user/it's lab"), "'/home/user/it'\\''s lab'");
      expect(shellEscape(r'$(rm -rf /)'), r"'$(rm -rf /)'");
    });
  });

  group('ShellIntegrationParser', () {
    test('parses OSC 633 event and strips marker from display output', () {
      final parser = ShellIntegrationParser();
      final cwdB64 = base64Encode(utf8.encode('/home/termlab/.termlab/labs/m01'));
      final cmdB64 = base64Encode(utf8.encode('ls -la'));

      final chunk =
          'readme.txt\r\n.secret_env\r\n\x1b]633;D;0;$cwdB64;$cmdB64\x07termlab:m01\$ ';
      final res = parser.feed(chunk);

      expect(res.displayOutput, 'readme.txt\r\n.secret_env\r\ntermlab:m01\$ ');
      expect(res.events, hasLength(1));
      final ev = res.events.first;
      expect(ev.exitCode, 0);
      expect(ev.cwd, '/home/termlab/.termlab/labs/m01');
      expect(ev.command, 'ls -la');
      expect(ev.cleanOutput, contains('.secret_env'));
    });

    test('reassembles OSC 633 sequence split across multiple TCP chunks', () {
      final parser = ShellIntegrationParser();
      final cwdB64 = base64Encode(utf8.encode('/tmp/lab'));
      final cmdB64 = base64Encode(utf8.encode('mkdir notes'));

      final r1 = parser.feed('output line\n\x1b]63');
      expect(r1.events, isEmpty);
      expect(r1.displayOutput, 'output line\n');

      final r2 = parser.feed('3;D;0;$cwdB64;');
      expect(r2.events, isEmpty);

      final r3 = parser.feed('$cmdB64\x07prompt\$ ');
      expect(r3.events, hasLength(1));
      expect(r3.events.first.command, 'mkdir notes');
      expect(r3.events.first.cwd, '/tmp/lab');
      expect(r3.displayOutput, 'prompt\$ ');
    });
  });
}
