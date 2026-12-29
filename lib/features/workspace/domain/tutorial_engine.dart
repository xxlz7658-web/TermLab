import 'package:termlab/core/ssh/shell_integration.dart';
import 'package:termlab/core/ssh/ssh_transport.dart';
import 'package:termlab/features/workspace/domain/effect_diff_engine.dart';
import 'package:termlab/features/workspace/domain/models/lesson_models.dart';
import 'package:termlab/features/workspace/domain/verifier_engine.dart';

enum TutorialPhase {
  idle,
  preparingLab,
  awaitingAction,
  verifying,
  visualizingEffect,
  stepCompleted,
  lessonCompleted,
  error,
}

class TutorialState {
  const TutorialState({
    required this.lesson,
    required this.phase,
    required this.stepIndex,
    this.labRootDir = '',
    this.currentWorkingDir = '',
    this.hintsRevealed = 0,
    this.feedbackMessage,
    this.isOffWorkingDir = false,
    this.latestEffect,
    this.errorMessage,
  });

  final Lesson lesson;
  final TutorialPhase phase;
  final int stepIndex;
  final String labRootDir;
  final String currentWorkingDir;
  final int hintsRevealed;
  final String? feedbackMessage;
  final bool isOffWorkingDir;
  final EffectVisualizationResult? latestEffect;
  final String? errorMessage;

  LessonStep get currentStep =>
      lesson.steps[stepIndex.clamp(0, lesson.steps.length - 1)];

  bool get isLastStep => stepIndex >= lesson.steps.length - 1;

  double get progressRatio => lesson.steps.isEmpty
      ? 0
      : (phase == TutorialPhase.lessonCompleted
              ? lesson.steps.length
              : stepIndex) /
          lesson.steps.length;

  TutorialState copyWith({
    TutorialPhase? phase,
    int? stepIndex,
    String? labRootDir,
    String? currentWorkingDir,
    int? hintsRevealed,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? isOffWorkingDir,
    EffectVisualizationResult? latestEffect,
    bool clearEffect = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TutorialState(
      lesson: lesson,
      phase: phase ?? this.phase,
      stepIndex: stepIndex ?? this.stepIndex,
      labRootDir: labRootDir ?? this.labRootDir,
      currentWorkingDir: currentWorkingDir ?? this.currentWorkingDir,
      hintsRevealed: hintsRevealed ?? this.hintsRevealed,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      isOffWorkingDir: isOffWorkingDir ?? this.isOffWorkingDir,
      latestEffect: clearEffect ? null : (latestEffect ?? this.latestEffect),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Deterministic state machine coordinating lab setup, command verification,
/// before/after effect snapshots, and step transitions.
class TutorialEngine {
  TutorialEngine({
    required Lesson lesson,
    required this._transport,
    this._verifier = const VerificationEngine(),
    this._effectEngine = const EffectDiffEngine(),
    int initialStepIndex = 0,
  }) : _state = TutorialState(
          lesson: lesson,
          phase: TutorialPhase.idle,
          stepIndex: initialStepIndex.clamp(0, lesson.steps.length - 1),
        );

  final SshTransport _transport;
  final VerificationEngine _verifier;
  final EffectDiffEngine _effectEngine;

  TutorialState _state;
  EffectBaselineSnapshot _baseline = const EffectBaselineSnapshot();

  TutorialState get state => _state;

  /// Runs the lesson's idempotent setup commands over the silent Exec channel,
  /// resolves the absolute `$HOME/.termlab/labs/<workspace>` directory, and
  /// captures the first step's baseline snapshot.
  Future<TutorialState> prepareLab({bool resetStepIndex = false}) async {
    _state = _state.copyWith(
      phase: TutorialPhase.preparingLab,
      stepIndex: resetStepIndex ? 0 : _state.stepIndex,
      hintsRevealed: 0,
      clearFeedback: true,
      clearEffect: true,
      clearError: true,
      isOffWorkingDir: false,
    );

    try {
      // Run setup commands silently.
      for (final cmd in _state.lesson.labConfig.setupCommands) {
        final res = await _transport.exec(cmd);
        if (!res.isSuccess) {
          throw StateError(
            '初始化练习环境失败 (${res.exitCode}): ${res.stderr.trim().isEmpty ? cmd : res.stderr.trim()}',
          );
        }
      }

      // Resolve absolute path of lab directory.
      final pwdRes = await _transport.exec(
        'mkdir -p "\$HOME/${_state.lesson.labConfig.relativeLabPath}" && cd "\$HOME/${_state.lesson.labConfig.relativeLabPath}" && pwd',
      );
      if (!pwdRes.isSuccess || pwdRes.stdout.trim().isEmpty) {
        throw StateError('无法定位练习目录路径，请检查服务器写入权限。');
      }

      final labRoot = pwdRes.stdout.trim().split('\n').last.trim();
      _state = _state.copyWith(
        labRootDir: labRoot,
        currentWorkingDir: labRoot,
      );

      await _captureStepBaseline();

      _state = _state.copyWith(phase: TutorialPhase.awaitingAction);
      return _state;
    } catch (e) {
      _state = _state.copyWith(
        phase: TutorialPhase.error,
        errorMessage: e.toString(),
      );
      return _state;
    }
  }

  /// Processes a command completion event emitted by [ShellIntegrationParser].
  Future<TutorialState> onCommandFinished(CommandFinishedEvent event) async {
    if (_state.phase != TutorialPhase.awaitingAction &&
        _state.phase != TutorialPhase.stepCompleted) {
      return _state;
    }

    final cwd = event.cwd.isNotEmpty ? event.cwd : _state.currentWorkingDir;
    _state = _state.copyWith(
      currentWorkingDir: cwd,
      phase: TutorialPhase.verifying,
    );

    final ctx = VerificationContext(
      executedCommand: event.command,
      cleanOutput: event.cleanOutput,
      exitCode: event.exitCode,
      currentWorkingDir: cwd,
      labRootDir: _state.labRootDir,
      probeRunner: (cmd) => _transport.exec(cmd),
    );

    final result = await _verifier.evaluateStep(_state.currentStep, ctx);
    if (!result.passed) {
      _state = _state.copyWith(
        phase: TutorialPhase.awaitingAction,
        feedbackMessage: result.feedbackMessage,
        isOffWorkingDir: result.isOffWorkingDir,
      );
      return _state;
    }

    // Verification passed! Capture post-command effect diff if configured.
    final effect = await _effectEngine.computeEffect(
      config: _state.currentStep.effectVisualizer,
      baseline: _baseline,
      labRootDir: _state.labRootDir,
      currentWorkingDir: cwd,
      cleanOutput: event.cleanOutput,
      probeRunner: (cmd) => _transport.exec(cmd),
    );

    _state = _state.copyWith(
      phase: effect != null
          ? TutorialPhase.visualizingEffect
          : TutorialPhase.stepCompleted,
      feedbackMessage: result.feedbackMessage ?? _state.currentStep.successMessage,
      isOffWorkingDir: false,
      latestEffect: effect,
    );
    return _state;
  }

  /// Reveals the next progressive hint for the current step.
  TutorialState revealNextHint() {
    final maxHints = _state.currentStep.hints.length;
    if (_state.hintsRevealed < maxHints) {
      _state = _state.copyWith(hintsRevealed: _state.hintsRevealed + 1);
    }
    return _state;
  }

  /// Dismisses the effect visualization modal while keeping step completed.
  TutorialState dismissEffectPreview() {
    if (_state.phase == TutorialPhase.visualizingEffect) {
      _state = _state.copyWith(phase: TutorialPhase.stepCompleted);
    }
    return _state;
  }

  /// Advances to the next step or finishes the lesson.
  Future<TutorialState> advanceToNextStep() async {
    if (_state.isLastStep) {
      _state = _state.copyWith(
        phase: TutorialPhase.lessonCompleted,
        clearFeedback: true,
      );
      return _state;
    }

    _state = _state.copyWith(
      stepIndex: _state.stepIndex + 1,
      hintsRevealed: 0,
      clearFeedback: true,
      clearEffect: true,
      isOffWorkingDir: false,
      phase: TutorialPhase.awaitingAction,
    );

    await _captureStepBaseline();
    return _state;
  }

  Future<void> _captureStepBaseline() async {
    _baseline = await _effectEngine.captureBaseline(
      config: _state.currentStep.effectVisualizer,
      labRootDir: _state.labRootDir,
      currentWorkingDir: _state.currentWorkingDir,
      probeRunner: (cmd) => _transport.exec(cmd),
    );
  }
}
