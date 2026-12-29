import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:termlab/features/workspace/domain/models/lesson_models.dart';

void main() {
  test('all built-in course JSON assets conform to schema v1 and have valid regexes', () {
    final manifestFile = File('assets/courses/manifest.json');
    expect(manifestFile.existsSync(), isTrue);

    final manifest = CourseManifest.fromJson(
      jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>,
    );
    expect(manifest.schemaVersion, 1);
    expect(manifest.modules, isNotEmpty);

    final seenLessonIds = <String>{};

    for (final module in manifest.modules) {
      expect(module.lessonAssets, isNotEmpty, reason: 'Empty module ${module.id}');
      for (final assetPath in module.lessonAssets) {
        final file = File(assetPath);
        expect(file.existsSync(), isTrue, reason: 'Missing asset $assetPath');

        final lesson = Lesson.fromJson(
          jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
        );
        expect(lesson.schemaVersion, 1);
        expect(seenLessonIds.add(lesson.id), isTrue, reason: 'Duplicate lesson id ${lesson.id}');
        expect(lesson.steps, isNotEmpty);

        final seenStepIds = <String>{};
        for (final step in lesson.steps) {
          expect(seenStepIds.add(step.id), isTrue, reason: 'Duplicate step ${step.id} in ${lesson.id}');
          expect(step.exampleCommand.trim(), isNotEmpty);
          expect(step.hints, isNotEmpty);
          _validateRuleRegexes(step.verification);
        }
      }
    }
  });
}

void _validateRuleRegexes(VerificationRule rule) {
  switch (rule) {
    case CommandMatchRule():
      expect(() => RegExp(rule.pattern), returnsNormally);
    case OutputMatchRule():
      if (rule.regex != null) {
        expect(() => RegExp(rule.regex!), returnsNormally);
      }
    case RemoteProbeRule():
      expect(rule.probeCommand.trim(), isNotEmpty);
      if (rule.expectStdoutRegex != null) {
        expect(() => RegExp(rule.expectStdoutRegex!), returnsNormally);
      }
    case CwdMatchRule():
      expect(rule.relativePath, isNotEmpty);
    case CompositeRule():
      expect(['all', 'any'], contains(rule.operator));
      expect(rule.rules, isNotEmpty);
      for (final child in rule.rules) {
        _validateRuleRegexes(child);
      }
  }
}
