// Domain models matching `docs/03-tutorial-engine-and-schema.md` (schemaVersion: 1).

class CourseManifest {
  const CourseManifest({
    required this.schemaVersion,
    required this.modules,
  });

  factory CourseManifest.fromJson(Map<String, dynamic> json) {
    return CourseManifest(
      schemaVersion: json['schemaVersion'] as int? ?? 1,
      modules: (json['modules'] as List<dynamic>? ?? const [])
          .map((e) => CourseModuleMeta.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final int schemaVersion;
  final List<CourseModuleMeta> modules;
}

class CourseModuleMeta {
  const CourseModuleMeta({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.lessonAssets,
  });

  factory CourseModuleMeta.fromJson(Map<String, dynamic> json) {
    return CourseModuleMeta(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      icon: json['icon'] as String? ?? 'terminal',
      lessonAssets: (json['lessonAssets'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
    );
  }

  final String id;
  final String title;
  final String description;
  final String icon;
  final List<String> lessonAssets;
}

class Lesson {
  const Lesson({
    required this.schemaVersion,
    required this.id,
    required this.moduleId,
    required this.title,
    required this.subtitle,
    required this.estimatedMinutes,
    required this.difficulty,
    required this.commandsCovered,
    required this.labConfig,
    required this.steps,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      schemaVersion: json['schemaVersion'] as int? ?? 1,
      id: json['id'] as String,
      moduleId: json['moduleId'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String? ?? '',
      estimatedMinutes: json['estimatedMinutes'] as int? ?? 5,
      difficulty: json['difficulty'] as String? ?? 'beginner',
      commandsCovered: (json['commandsCovered'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
      labConfig: LabConfig.fromJson(json['labConfig'] as Map<String, dynamic>),
      steps: (json['steps'] as List<dynamic>)
          .map((e) => LessonStep.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final int schemaVersion;
  final String id;
  final String moduleId;
  final String title;
  final String subtitle;
  final int estimatedMinutes;
  final String difficulty;
  final List<String> commandsCovered;
  final LabConfig labConfig;
  final List<LessonStep> steps;
}

class LabConfig {
  const LabConfig({
    required this.workspaceName,
    required this.setupCommands,
    this.cleanupOnFinish = false,
  });

  factory LabConfig.fromJson(Map<String, dynamic> json) {
    return LabConfig(
      workspaceName: json['workspaceName'] as String,
      setupCommands: (json['setupCommands'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
      cleanupOnFinish: json['cleanupOnFinish'] as bool? ?? false,
    );
  }

  final String workspaceName;
  final List<String> setupCommands;
  final bool cleanupOnFinish;

  /// Relative path under remote user's `$HOME`.
  String get relativeLabPath => '.termlab/labs/$workspaceName';
}

class LessonStep {
  const LessonStep({
    required this.id,
    required this.title,
    required this.instruction,
    required this.hints,
    required this.exampleCommand,
    required this.verification,
    required this.successMessage,
    this.commandSyntax,
    this.expectedWorkingDir,
    this.effectVisualizer,
  });

  factory LessonStep.fromJson(Map<String, dynamic> json) {
    return LessonStep(
      id: json['id'] as String,
      title: json['title'] as String,
      instruction: json['instruction'] as String,
      commandSyntax: json['commandSyntax'] != null
          ? CommandSyntax.fromJson(
              json['commandSyntax'] as Map<String, dynamic>,
            )
          : null,
      expectedWorkingDir: json['expectedWorkingDir'] as String?,
      hints: (json['hints'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
      exampleCommand: json['exampleCommand'] as String,
      verification: VerificationRule.fromJson(
        json['verification'] as Map<String, dynamic>,
      ),
      effectVisualizer: json['effectVisualizer'] != null
          ? EffectConfig.fromJson(
              json['effectVisualizer'] as Map<String, dynamic>,
            )
          : null,
      successMessage: json['successMessage'] as String? ?? '步骤已完成！',
    );
  }

  final String id;
  final String title;
  final String instruction;
  final CommandSyntax? commandSyntax;
  final String? expectedWorkingDir;
  final List<String> hints;
  final String exampleCommand;
  final VerificationRule verification;
  final EffectConfig? effectVisualizer;
  final String successMessage;
}

class CommandSyntax {
  const CommandSyntax({
    required this.command,
    required this.summary,
    required this.parts,
  });

  factory CommandSyntax.fromJson(Map<String, dynamic> json) {
    return CommandSyntax(
      command: json['command'] as String,
      summary: json['summary'] as String? ?? '',
      parts: (json['parts'] as List<dynamic>? ?? const [])
          .map((e) => SyntaxPart.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final String command;
  final String summary;
  final List<SyntaxPart> parts;
}

class SyntaxPart {
  const SyntaxPart({required this.token, required this.desc});

  factory SyntaxPart.fromJson(Map<String, dynamic> json) {
    return SyntaxPart(
      token: json['token'] as String,
      desc: json['desc'] as String,
    );
  }

  final String token;
  final String desc;
}

sealed class VerificationRule {
  const VerificationRule({this.failureHint});

  factory VerificationRule.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    switch (type) {
      case 'command_match':
        return CommandMatchRule(
          pattern: json['pattern'] as String,
          requireZeroExit: json['requireZeroExit'] as bool? ?? true,
          failureHint: json['failureHint'] as String?,
        );
      case 'output_match':
        return OutputMatchRule(
          contains: json['contains'] as String?,
          regex: json['regex'] as String?,
          caseSensitive: json['caseSensitive'] as bool? ?? true,
          requireZeroExit: json['requireZeroExit'] as bool? ?? true,
          failureHint: json['failureHint'] as String?,
        );
      case 'remote_probe':
        return RemoteProbeRule(
          probeCommand: json['probeCommand'] as String,
          expectExitCode: json['expectExitCode'] as int? ?? 0,
          expectStdoutRegex: json['expectStdoutRegex'] as String?,
          failureHint: json['failureHint'] as String?,
        );
      case 'cwd_match':
        return CwdMatchRule(
          relativePath: json['relativePath'] as String,
          failureHint: json['failureHint'] as String?,
        );
      case 'composite':
        return CompositeRule(
          operator: json['operator'] as String? ?? 'all',
          rules: (json['rules'] as List<dynamic>)
              .map((e) => VerificationRule.fromJson(e as Map<String, dynamic>))
              .toList(),
          failureHint: json['failureHint'] as String?,
        );
      default:
        throw FormatException('Unsupported verification rule type: $type');
    }
  }

  final String? failureHint;
}

class CommandMatchRule extends VerificationRule {
  const CommandMatchRule({
    required this.pattern,
    this.requireZeroExit = true,
    super.failureHint,
  });

  final String pattern;
  final bool requireZeroExit;
}

class OutputMatchRule extends VerificationRule {
  const OutputMatchRule({
    this.contains,
    this.regex,
    this.caseSensitive = true,
    this.requireZeroExit = true,
    super.failureHint,
  });

  final String? contains;
  final String? regex;
  final bool caseSensitive;
  final bool requireZeroExit;
}

class RemoteProbeRule extends VerificationRule {
  const RemoteProbeRule({
    required this.probeCommand,
    this.expectExitCode = 0,
    this.expectStdoutRegex,
    super.failureHint,
  });

  final String probeCommand;
  final int expectExitCode;
  final String? expectStdoutRegex;
}

class CwdMatchRule extends VerificationRule {
  const CwdMatchRule({
    required this.relativePath,
    super.failureHint,
  });

  final String relativePath;
}

class CompositeRule extends VerificationRule {
  const CompositeRule({
    required this.operator,
    required this.rules,
    super.failureHint,
  });

  /// `all` (AND) or `any` (OR).
  final String operator;
  final List<VerificationRule> rules;
}

class EffectConfig {
  const EffectConfig({
    required this.type,
    required this.caption,
    this.targetPath,
    this.highlightTerms = const [],
  });

  factory EffectConfig.fromJson(Map<String, dynamic> json) {
    return EffectConfig(
      type: json['type'] as String,
      caption: json['caption'] as String? ?? '',
      targetPath: json['targetPath'] as String?,
      highlightTerms: (json['highlightTerms'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
    );
  }

  /// fs_tree_diff | permission_matrix | file_content_diff | output_highlight | path_breadcrumb
  final String type;
  final String caption;
  final String? targetPath;
  final List<String> highlightTerms;
}
