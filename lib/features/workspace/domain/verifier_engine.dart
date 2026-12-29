import 'package:path/path.dart' as p;
import 'package:termlab/core/ssh/ssh_transport.dart';
import 'package:termlab/core/utils/ansi_parser.dart';
import 'package:termlab/features/workspace/domain/models/lesson_models.dart';

typedef RemoteProbeRunner = Future<SshExecResult> Function(String command);

class VerificationContext {
  const VerificationContext({
    required this.executedCommand,
    required this.cleanOutput,
    required this.exitCode,
    required this.currentWorkingDir,
    required this.labRootDir,
    required this.probeRunner,
  });

  final String executedCommand;
  final String cleanOutput;
  final int exitCode;
  final String currentWorkingDir;
  final String labRootDir;
  final RemoteProbeRunner probeRunner;
}

class VerificationResult {
  const VerificationResult({
    required this.passed,
    this.feedbackMessage,
    this.isOffWorkingDir = false,
  });

  final bool passed;
  final String? feedbackMessage;
  final bool isOffWorkingDir;
}

/// Evaluates multi-strategy [VerificationRule]s against terminal events and
/// silent SSH remote probes.
class VerificationEngine {
  const VerificationEngine();

  Future<VerificationResult> evaluateStep(
    LessonStep step,
    VerificationContext ctx,
  ) async {
    final result = await evaluateRule(step.verification, ctx);
    if (result.passed) {
      return VerificationResult(
        passed: true,
        feedbackMessage: step.successMessage,
      );
    }

    // Contextual feedback: exit code 127 = command not found.
    if (ctx.exitCode == 127) {
      return VerificationResult(
        passed: false,
        feedbackMessage: '命令未找到（exit 127），请检查命令拼写与大小写是否正确。',
      );
    }

    // Contextual feedback: check if learner wandered outside expected working dir.
    if (step.expectedWorkingDir != null && ctx.currentWorkingDir.isNotEmpty) {
      final expectedAbs = _resolveLabPath(ctx.labRootDir, step.expectedWorkingDir!);
      final normalizedCwd = p.posix.normalize(ctx.currentWorkingDir);
      if (normalizedCwd != expectedAbs) {
        return VerificationResult(
          passed: false,
          isOffWorkingDir: true,
          feedbackMessage:
              result.feedbackMessage ?? '你当前不在本步预期的练习目录中（$normalizedCwd），可点击「回到练习目录」。',
        );
      }
    }

    return result;
  }

  Future<VerificationResult> evaluateRule(
    VerificationRule rule,
    VerificationContext ctx,
  ) async {
    switch (rule) {
      case CommandMatchRule():
        return _evalCommandMatch(rule, ctx);
      case OutputMatchRule():
        return _evalOutputMatch(rule, ctx);
      case RemoteProbeRule():
        return _evalRemoteProbe(rule, ctx);
      case CwdMatchRule():
        return _evalCwdMatch(rule, ctx);
      case CompositeRule():
        return _evalComposite(rule, ctx);
    }
  }

  VerificationResult _evalCommandMatch(
    CommandMatchRule rule,
    VerificationContext ctx,
  ) {
    if (rule.requireZeroExit && ctx.exitCode != 0) {
      return VerificationResult(
        passed: false,
        feedbackMessage: rule.failureHint ?? '命令执行返回了非零状态码（${ctx.exitCode}），请检查参数。',
      );
    }
    final regex = RegExp(rule.pattern);
    final matched = regex.hasMatch(ctx.executedCommand.trim());
    return VerificationResult(
      passed: matched,
      feedbackMessage: matched ? null : rule.failureHint,
    );
  }

  VerificationResult _evalOutputMatch(
    OutputMatchRule rule,
    VerificationContext ctx,
  ) {
    if (rule.requireZeroExit && ctx.exitCode != 0) {
      return VerificationResult(
        passed: false,
        feedbackMessage: rule.failureHint ?? '命令执行失败（退出码 ${ctx.exitCode}）。',
      );
    }

    final output = ctx.cleanOutput;
    var ok = true;

    if (rule.contains != null) {
      if (rule.caseSensitive) {
        ok = ok && output.contains(rule.contains!);
      } else {
        ok = ok && output.toLowerCase().contains(rule.contains!.toLowerCase());
      }
    }

    if (rule.regex != null) {
      final rx = RegExp(
        rule.regex!,
        caseSensitive: rule.caseSensitive,
        multiLine: true,
      );
      ok = ok && rx.hasMatch(output);
    }

    return VerificationResult(
      passed: ok,
      feedbackMessage: ok ? null : rule.failureHint,
    );
  }

  Future<VerificationResult> _evalRemoteProbe(
    RemoteProbeRule rule,
    VerificationContext ctx,
  ) async {
    final interpolated = interpolateProbeTemplate(
      rule.probeCommand,
      labRootDir: ctx.labRootDir,
      currentWorkingDir: ctx.currentWorkingDir,
    );

    final res = await ctx.probeRunner(interpolated);
    var ok = res.exitCode == rule.expectExitCode;

    if (ok && rule.expectStdoutRegex != null) {
      final rx = RegExp(rule.expectStdoutRegex!, multiLine: true);
      ok = rx.hasMatch(res.stdout.trim());
    }

    return VerificationResult(
      passed: ok,
      feedbackMessage: ok ? null : rule.failureHint,
    );
  }

  VerificationResult _evalCwdMatch(
    CwdMatchRule rule,
    VerificationContext ctx,
  ) {
    final expected = _resolveLabPath(ctx.labRootDir, rule.relativePath);
    final actual = p.posix.normalize(ctx.currentWorkingDir);
    final ok = actual == expected;
    return VerificationResult(
      passed: ok,
      feedbackMessage: ok ? null : rule.failureHint,
    );
  }

  Future<VerificationResult> _evalComposite(
    CompositeRule rule,
    VerificationContext ctx,
  ) async {
    if (rule.rules.isEmpty) {
      return const VerificationResult(passed: true);
    }

    if (rule.operator == 'any') {
      String? firstFailure;
      for (final child in rule.rules) {
        final res = await evaluateRule(child, ctx);
        if (res.passed) {
          return const VerificationResult(passed: true);
        }
        firstFailure ??= res.feedbackMessage;
      }
      return VerificationResult(
        passed: false,
        feedbackMessage: rule.failureHint ?? firstFailure,
      );
    }

    // Default: 'all' (AND)
    for (final child in rule.rules) {
      final res = await evaluateRule(child, ctx);
      if (!res.passed) {
        return VerificationResult(
          passed: false,
          feedbackMessage: res.feedbackMessage ?? rule.failureHint,
        );
      }
    }
    return const VerificationResult(passed: true);
  }

  /// Safely substitutes `{{LAB_DIR}}` and `{{CWD}}` placeholders using POSIX
  /// single-quote escaping to prevent shell injection.
  static String interpolateProbeTemplate(
    String template, {
    required String labRootDir,
    required String currentWorkingDir,
  }) {
    return template
        .replaceAll('{{LAB_DIR}}', shellEscape(labRootDir))
        .replaceAll('{{CWD}}', shellEscape(currentWorkingDir));
  }

  static String _resolveLabPath(String labRootDir, String relativePath) {
    if (relativePath == '.' || relativePath.isEmpty) {
      return p.posix.normalize(labRootDir);
    }
    return p.posix.normalize(p.posix.join(labRootDir, relativePath));
  }
}
