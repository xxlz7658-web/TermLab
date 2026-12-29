import 'package:flutter_test/flutter_test.dart';
import 'package:termlab/core/ssh/shell_integration.dart';
import 'package:termlab/core/ssh/ssh_transport.dart';
import 'package:termlab/features/workspace/domain/effect_diff_engine.dart';
import 'package:termlab/features/workspace/domain/models/lesson_models.dart';
import 'package:termlab/features/workspace/domain/tutorial_engine.dart';
import 'package:termlab/features/workspace/domain/verifier_engine.dart';

class FakeSshTransport implements SshTransport {
  FakeSshTransport({required this.onExec});

  final Future<SshExecResult> Function(String command) onExec;
  bool _connected = true;

  @override
  bool get isConnected => _connected;

  @override
  Future<void> connect(
    SshConnectionConfig config, {
    HostKeyPromptCallback? onHostKeyPrompt,
  }) async {
    _connected = true;
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
  }

  @override
  Future<SshExecResult> exec(
    String command, {
    Duration timeout = const Duration(seconds: 8),
  }) =>
      onExec(command);

  @override
  Future<SshShellSession> openShell({
    int cols = 80,
    int rows = 24,
    String terminalType = 'xterm-256color',
  }) {
    throw UnimplementedError();
  }

  @override
  Future<bool> ping({Duration timeout = const Duration(seconds: 3)}) async =>
      _connected;
}

void main() {
  group('EffectDiffEngine', () {
    test('parses permission string into rwx flags and octal', () {
      final bits = PermissionBits.parse('-rwxr-xr-x');
      expect(bits.octal, '755');
      expect(bits.ownerRead, isTrue);
      expect(bits.ownerWrite, isTrue);
      expect(bits.ownerExec, isTrue);
      expect(bits.groupWrite, isFalse);
      expect(bits.otherExec, isTrue);

      final bits644 = PermissionBits.parse('-rw-r--r--');
      expect(bits644.octal, '644');
      expect(bits644.ownerExec, isFalse);
    });

    test('computes directory tree diff accurately', () {
      const engine = EffectDiffEngine();
      final diff = engine.buildFsTreeDiff(
        rootLabel: 'm02_l01',
        before: {'readme.txt': 'f', 'temp.tmp': 'f'},
        after: {'readme.txt': 'f', 'notes': 'd'},
        caption: 'diff test',
      );

      final byPath = {for (final i in diff.items) i.relativePath: i};
      expect(byPath['readme.txt']!.change, FsChangeKind.unchanged);
      expect(byPath['temp.tmp']!.change, FsChangeKind.removed);
      expect(byPath['notes']!.change, FsChangeKind.added);
      expect(byPath['notes']!.isDirectory, isTrue);
    });
  });

  group('VerificationEngine & TutorialEngine end-to-end', () {
    test('runs prepareLab, rejects wrong attempt, verifies right command, and computes effect', () async {
      var notesCreated = false;
      final transport = FakeSshTransport(
        onExec: (cmd) async {
          if (cmd.contains('&& pwd')) {
            return const SshExecResult(
              exitCode: 0,
              stdout: '/home/termlab/.termlab/labs/demo\n',
              stderr: '',
            );
          }
          if (cmd.contains('test -d')) {
            return SshExecResult(
              exitCode: notesCreated ? 0 : 1,
              stdout: '',
              stderr: '',
            );
          }
          if (cmd.contains('find . -maxdepth 3')) {
            return SshExecResult(
              exitCode: 0,
              stdout: notesCreated ? 'd:notes\nf:readme.txt\n' : 'f:readme.txt\n',
              stderr: '',
            );
          }
          return const SshExecResult(exitCode: 0, stdout: '', stderr: '');
        },
      );

      final lesson = Lesson(
        schemaVersion: 1,
        id: 'demo_lesson',
        moduleId: 'mod_1',
        title: 'Demo',
        subtitle: 'Demo subtitle',
        estimatedMinutes: 3,
        difficulty: 'beginner',
        commandsCovered: const ['mkdir'],
        labConfig: const LabConfig(
          workspaceName: 'demo',
          setupCommands: ['mkdir -p ~/.termlab/labs/demo'],
        ),
        steps: const [
          LessonStep(
            id: 'step_1',
            title: 'Create notes',
            instruction: 'Run mkdir notes',
            expectedWorkingDir: '.',
            hints: ['Try mkdir notes'],
            exampleCommand: 'mkdir notes',
            verification: RemoteProbeRule(
              probeCommand: 'test -d {{LAB_DIR}}/notes',
              expectExitCode: 0,
              failureHint: 'notes dir missing',
            ),
            effectVisualizer: EffectConfig(
              type: 'fs_tree_diff',
              targetPath: '.',
              caption: 'notes created!',
            ),
            successMessage: 'Great job!',
          ),
        ],
      );

      final engine = TutorialEngine(lesson: lesson, transport: transport);
      final prepared = await engine.prepareLab();
      expect(prepared.phase, TutorialPhase.awaitingAction);
      expect(prepared.labRootDir, '/home/termlab/.termlab/labs/demo');

      // Wrong attempt before creating notes
      final failed = await engine.onCommandFinished(
        const CommandFinishedEvent(
          exitCode: 0,
          cwd: '/home/termlab/.termlab/labs/demo',
          command: 'ls',
          cleanOutput: 'readme.txt',
        ),
      );
      expect(failed.phase, TutorialPhase.awaitingAction);
      expect(failed.feedbackMessage, 'notes dir missing');

      // Now simulate user running `mkdir notes`
      notesCreated = true;
      final passed = await engine.onCommandFinished(
        const CommandFinishedEvent(
          exitCode: 0,
          cwd: '/home/termlab/.termlab/labs/demo',
          command: 'mkdir notes',
          cleanOutput: '',
        ),
      );
      expect(passed.phase, TutorialPhase.visualizingEffect);
      expect(passed.latestEffect, isA<FsTreeDiffEffect>());
      final fsEffect = passed.latestEffect! as FsTreeDiffEffect;
      expect(
        fsEffect.items.any(
          (i) => i.relativePath == 'notes' && i.change == FsChangeKind.added,
        ),
        isTrue,
      );

      final finished = await engine.advanceToNextStep();
      expect(finished.phase, TutorialPhase.lessonCompleted);
    });

    test('interpolates probe template safely with POSIX quotes', () {
      final out = VerificationEngine.interpolateProbeTemplate(
        'test -f {{LAB_DIR}}/file.txt',
        labRootDir: "/home/user's/lab",
        currentWorkingDir: '/tmp',
      );
      expect(out, "test -f '/home/user'\\''s/lab'/file.txt");
    });
  });
}
