import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' as drift;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:termlab/app/providers.dart';
import 'package:termlab/app/theme/app_theme.dart';
import 'package:termlab/core/database/app_database.dart';
import 'package:termlab/core/ssh/shell_integration.dart';
import 'package:termlab/core/ssh/ssh_transport.dart';
import 'package:termlab/core/utils/ansi_parser.dart';
import 'package:termlab/features/servers/data/server_repository.dart';
import 'package:termlab/features/servers/presentation/host_key_dialog.dart';
import 'package:termlab/features/workspace/domain/models/lesson_models.dart';
import 'package:termlab/features/workspace/domain/tutorial_engine.dart';
import 'package:termlab/features/workspace/presentation/widgets/effect_visualizer_card.dart';
import 'package:termlab/features/workspace/presentation/widgets/linux_accessory_keyboard.dart';
import 'package:termlab/features/workspace/presentation/widgets/mobile_terminal_input.dart';
import 'package:uuid/uuid.dart';
import 'package:xterm/xterm.dart';

enum _ConnectionBadgeState { connecting, connected, reconnecting, disconnected }

class WorkspacePage extends ConsumerStatefulWidget {
  const WorkspacePage({
    super.key,
    required this.lessonId,
    this.serverId,
  });

  final String lessonId;
  final String? serverId;

  @override
  ConsumerState<WorkspacePage> createState() => _WorkspacePageState();
}

class _WorkspacePageState extends ConsumerState<WorkspacePage>
    with WidgetsBindingObserver {
  late final Terminal _terminal;
  late final TerminalController _terminalController;
  late final FocusNode _terminalFocusNode;
  final ShellIntegrationParser _shellParser = ShellIntegrationParser();

  SshTransport? _transport;
  SshShellSession? _shell;
  StreamSubscription<List<int>>? _stdoutSub;
  StreamSubscription<List<int>>? _stderrSub;

  ServerProfile? _server;
  Lesson? _lesson;
  TutorialEngine? _engine;
  TutorialState? _tutorialState;

  _ConnectionBadgeState _connState = _ConnectionBadgeState.connecting;
  String? _connectionError;
  String? _cachedPromptPassword;
  double _splitRatio = 0.42;
  bool _ctrlActive = false;
  bool _shellReady = false;
  Completer<void>? _shellReadyCompleter;
  final StringBuffer _pendingLineBuffer = StringBuffer();
  final Stopwatch _sessionStopwatch = Stopwatch();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _terminal = Terminal(maxLines: 2000);
    _terminalController = TerminalController();
    _terminalFocusNode = FocusNode();
    _terminal.onOutput = _handleTerminalOutput;
    _terminal.onResize = (w, h, pw, ph) {
      _shell?.resize(w, h);
    };
    _sessionStopwatch.start();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sessionStopwatch.stop();
    unawaited(_teardownConnection());
    _terminalFocusNode.dispose();
    _terminalController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _connState == _ConnectionBadgeState.connected) {
      unawaited(_verifyOrReconnect());
    }
  }

  Future<void> _bootstrap() async {
    try {
      final lesson =
          await ref.read(courseRepositoryProvider).getLessonById(widget.lessonId);
      if (lesson == null) {
        setState(() {
          _connState = _ConnectionBadgeState.disconnected;
          _connectionError = '未找到课程：${widget.lessonId}';
        });
        return;
      }

      final db = ref.read(appDatabaseProvider);
      final targetServerId = widget.serverId ?? ref.read(activeServerIdProvider);
      ServerProfile? server;
      if (targetServerId != null) {
        server = await db.getServerById(targetServerId);
      }
      server ??= (await db.getAllServers()).firstOrNull;

      if (server == null) {
        setState(() {
          _lesson = lesson;
          _connState = _ConnectionBadgeState.disconnected;
          _connectionError = '请先在「服务器」页面添加一台 Linux 服务器。';
        });
        return;
      }

      final existingProgress = await db.getLessonProgress(lesson.id);
      final initialStep = existingProgress != null &&
              existingProgress.status == 'in_progress' &&
              existingProgress.currentStepIndex < lesson.steps.length
          ? existingProgress.currentStepIndex
          : 0;

      setState(() {
        _lesson = lesson;
        _server = server;
      });

      await _connectAndStartLab(initialStepIndex: initialStep);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _connState = _ConnectionBadgeState.disconnected;
        _connectionError = e.toString();
      });
    }
  }

  Future<void> _connectAndStartLab({
    int initialStepIndex = 0,
    bool isReconnect = false,
  }) async {
    final server = _server;
    final lesson = _lesson;
    if (server == null || lesson == null) return;

    setState(() {
      _connState = isReconnect
          ? _ConnectionBadgeState.reconnecting
          : _ConnectionBadgeState.connecting;
      _connectionError = null;
      _shellReady = false;
    });

    await _teardownConnection();

    final repo = ref.read(serverRepositoryProvider);
    final authMode = ServerRepository.authModeFromDb(server.authType);
    if (authMode == SshAuthMode.passwordPrompt && _cachedPromptPassword == null) {
      if (!mounted) return;
      final pwd = await showPasswordPromptDialog(
        context,
        serverLabel: '${server.host}:${server.port}',
        username: server.username,
      );
      if (pwd == null) {
        setState(() {
          _connState = _ConnectionBadgeState.disconnected;
          _connectionError = '已取消输入密码。';
        });
        return;
      }
      _cachedPromptPassword = pwd;
    }

    final transport = ref.read(sshTransportFactoryProvider)();
    _transport = transport;

    try {
      final config = await repo.buildConnectionConfig(
        server,
        promptPasswordOverride: _cachedPromptPassword,
      );
      _terminal.write(
        isReconnect
            ? '\r\n\x1b[33m--- 正在重新连接 ${server.host}:${server.port} ---\x1b[0m\r\n'
            : '\x1b[36m正在连接 ${server.username}@${server.host}:${server.port} ...\x1b[0m\r\n',
      );

      await transport.connect(
        config,
        onHostKeyPrompt: (req) => mounted
            ? showHostKeyVerificationDialog(context, req)
            : Future.value(false),
      );

      // Initialize or re-bind tutorial engine.
      if (_engine == null || !isReconnect) {
        _engine = TutorialEngine(
          lesson: lesson,
          transport: transport,
          initialStepIndex: initialStepIndex,
        );
        final prepared = await _engine!.prepareLab();
        if (!mounted) return;
        setState(() => _tutorialState = prepared);
        await _persistProgress(prepared);
      }

      final targetDir = _tutorialState?.currentWorkingDir.isNotEmpty == true
          ? _tutorialState!.currentWorkingDir
          : '\$HOME/${lesson.labConfig.relativeLabPath}';

      // Open interactive PTY channel.
      final shell = await transport.openShell(
        cols: _terminal.viewWidth > 0 ? _terminal.viewWidth : 80,
        rows: _terminal.viewHeight > 0 ? _terminal.viewHeight : 24,
      );
      _shell = shell;

      _stdoutSub = shell.stdout.listen(_onPtyBytes);
      _stderrSub = shell.stderr.listen(_onPtyBytes);
      unawaited(
        shell.done.whenComplete(() {
          if (mounted && _connState == _ConnectionBadgeState.connected) {
            setState(() => _connState = _ConnectionBadgeState.disconnected);
          }
        }),
      );

      // Suppress login banners / MOTD / init-script echo until READY sentinel arrives.
      _shellParser.expectReadySignal();
      _shellReadyCompleter = Completer<void>();
      shell.writeString('${ShellIntegrationParser.buildInitScript(targetDir)}\n');

      // Wait for READY signal (with a 3s fallback for non-standard shells).
      await _shellReadyCompleter!.future.timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          _shellParser.stopSuppressing();
          _shellReady = true;
        },
      );

      if (!mounted) return;
      setState(() => _connState = _ConnectionBadgeState.connected);
    } catch (e) {
      await _teardownConnection();
      if (!mounted) return;
      setState(() {
        _connState = _ConnectionBadgeState.disconnected;
        _connectionError = e.toString();
      });
      _terminal.write('\r\n\x1b[31m连接失败：$e\x1b[0m\r\n');
    }
  }

  Future<void> _verifyOrReconnect() async {
    final transport = _transport;
    if (transport == null) return;
    final alive = await transport.ping();
    if (!alive && mounted) {
      await _connectAndStartLab(isReconnect: true);
    }
  }

  Future<void> _teardownConnection() async {
    await _stdoutSub?.cancel();
    await _stderrSub?.cancel();
    _stdoutSub = null;
    _stderrSub = null;
    await _shell?.close();
    _shell = null;
    await _transport?.disconnect();
    _transport = null;
  }

  void _onPtyBytes(List<int> bytes) {
    final decoded = utf8.decode(bytes, allowMalformed: true);
    final parsed = _shellParser.feed(decoded);

    if (parsed.readySignalReceived) {
      _shellReady = true;
      if (_shellReadyCompleter != null && !_shellReadyCompleter!.isCompleted) {
        _shellReadyCompleter!.complete();
      }
      _terminal.write('\x1b[2J\x1b[H');
      if (_server != null) {
        _terminal.write(
          '\x1b[32m✓ 已连接 ${_server!.username}@${_server!.host}\x1b[0m\r\n',
        );
      }
    }

    if (parsed.displayOutput.isNotEmpty) {
      _terminal.write(parsed.displayOutput);
    }

    if (!_shellReady) return;

    for (final event in parsed.events) {
      // Ignore empty prompt ticks (e.g. pressing Enter on empty line or initial clear).
      if (event.command.isEmpty ||
          event.command.contains('__termlab_prompt')) {
        continue;
      }
      unawaited(_handleCommandFinished(event));
    }
  }

  Future<void> _handleCommandFinished(CommandFinishedEvent event) async {
    final engine = _engine;
    if (engine == null) return;

    final prevPhase = engine.state.phase;
    final stepId = engine.state.currentStep.id;
    final nextState = await engine.onCommandFinished(event);
    if (!mounted) return;

    setState(() => _tutorialState = nextState);
    await _persistProgress(nextState, attemptStepId: stepId, attemptCmd: event.command);

    if (prevPhase != TutorialPhase.visualizingEffect &&
        nextState.phase == TutorialPhase.visualizingEffect &&
        nextState.latestEffect != null) {
      _openEffectSheet(nextState);
    }
  }

  void _handleTerminalOutput(String data) {
    final shell = _shell;
    if (shell == null) return;

    var outgoing = data.replaceAll('\r\n', '\r').replaceAll('\n', '\r');
    // Apply sticky Ctrl modifier from mobile accessory keyboard.
    if (_ctrlActive && outgoing.length == 1) {
      final code = outgoing.toUpperCase().codeUnitAt(0);
      if (code >= 64 && code <= 95) {
        outgoing = String.fromCharCode(code - 64);
      }
      setState(() => _ctrlActive = false);
    }

    // Track pending command line for client-side safety guard before Enter.
    final safetyEnabled = ref.read(safetyGuardEnabledProvider);
    if (safetyEnabled && (outgoing.contains('\r') || outgoing.contains('\n'))) {
      final candidate = _pendingLineBuffer.toString() +
          outgoing.replaceAll('\r', '').replaceAll('\n', '');
      _pendingLineBuffer.clear();

      final safety = ref.read(commandSafetyAnalyzerProvider).analyze(
            candidate,
            currentWorkingDir: _tutorialState?.currentWorkingDir,
            labRootDir: _tutorialState?.labRootDir,
          );

      if (safety.isBlocked) {
        // Send Ctrl+U to clear the dangerous pending line on remote shell.
        shell.writeString('\x15');
        _showSafetyBlockedDialog(candidate, safety.reason ?? '高危命令已拦截。');
        return;
      }

      if (safety.requiresConfirmation) {
        unawaited(_confirmRiskyCommand(shell, outgoing, candidate, safety.reason ?? ''));
        return;
      }
    } else if (outgoing == '\x7f' || outgoing == '\b') {
      final current = _pendingLineBuffer.toString();
      if (current.isNotEmpty) {
        _pendingLineBuffer
          ..clear()
          ..write(current.substring(0, current.length - 1));
      }
    } else if (outgoing == '\x03' || outgoing == '\x15') {
      _pendingLineBuffer.clear();
    } else if (!outgoing.startsWith('\x1b')) {
      _pendingLineBuffer.write(outgoing);
    }

    shell.writeString(outgoing);
  }

  Future<void> _showSafetyBlockedDialog(String cmd, String reason) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.shield_rounded, color: AppTheme.accentRed),
            SizedBox(width: 8),
            Text('安全拦截：已阻止高危命令'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(reason),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.terminalBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                cmd,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: AppTheme.accentRed,
                ),
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('明白了'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRiskyCommand(
    SshShellSession shell,
    String outgoingEnter,
    String candidate,
    String reason,
  ) async {
    if (!mounted) return;
    final allow = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppTheme.accentAmber),
            SizedBox(width: 8),
            Text('操作风险提示'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(reason),
            const SizedBox(height: 8),
            Text(
              '待执行命令：$candidate',
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消执行'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentAmber),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('仍要执行'),
          ),
        ],
      ),
    );
    if (allow == true) {
      shell.writeString(outgoingEnter);
    } else {
      shell.writeString('\x15'); // Ctrl+U clears the typed line safely
    }
  }

  void _openEffectSheet(TutorialState state) {
    final effect = state.latestEffect;
    if (effect == null || !mounted) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => EffectVisualizerCard(
        effect: effect,
        continueLabel: state.isLastStep ? '完成本课程' : '进入下一步',
        onContinue: () {
          Navigator.of(ctx).pop();
          unawaited(_advanceStep());
        },
      ),
    ).whenComplete(() {
      if (_engine != null && mounted) {
        setState(() => _tutorialState = _engine!.dismissEffectPreview());
      }
    });
  }

  Future<void> _advanceStep() async {
    final engine = _engine;
    if (engine == null) return;
    final next = await engine.advanceToNextStep();
    if (!mounted) return;
    setState(() => _tutorialState = next);
    await _persistProgress(next);

    if (next.phase == TutorialPhase.lessonCompleted && mounted) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.celebration_rounded, color: AppTheme.accentGreen),
              SizedBox(width: 8),
              Text('课程已完成！'),
            ],
          ),
          content: Text(
            '恭喜你完成了「${next.lesson.title}」的全部 ${next.lesson.steps.length} 个实操步骤！\n\n本次掌握命令：${next.lesson.commandsCovered.join("、")}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('留在此终端继续探索'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                if (mounted) Navigator.of(context).pop();
              },
              child: const Text('返回课程中心'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _resetLabEnvironment() async {
    final engine = _engine;
    if (engine == null) return;
    final prepared = await engine.prepareLab(resetStepIndex: true);
    if (!mounted) return;
    setState(() => _tutorialState = prepared);
    if (prepared.labRootDir.isNotEmpty) {
      _shell?.writeString('cd ${shellEscape(prepared.labRootDir)} && clear\n');
    }
    await _persistProgress(prepared);
  }

  Future<void> _returnToExpectedDir() async {
    final st = _tutorialState;
    if (st == null || st.labRootDir.isEmpty) return;
    final rel = st.currentStep.expectedWorkingDir ?? '.';
    final abs = rel == '.' || rel.isEmpty
        ? st.labRootDir
        : p.posix.normalize(p.posix.join(st.labRootDir, rel));
    _shell?.writeString('cd ${shellEscape(abs)}\n');
  }

  void _fillExampleCommand(String cmd) {
    // Clear current line (Ctrl+U) and type example command without Enter so
    // the learner can inspect it and press Enter themselves.
    _pendingLineBuffer
      ..clear()
      ..write(cmd);
    _shell?.writeString('\x15$cmd');
  }

  Future<void> _persistProgress(
    TutorialState st, {
    String? attemptStepId,
    String? attemptCmd,
  }) async {
    final db = ref.read(appDatabaseProvider);
    final existing = await db.getLessonProgress(st.lesson.id);
    final progressId = existing?.id ?? const Uuid().v4();
    final isDone = st.phase == TutorialPhase.lessonCompleted;
    final completedSteps = isDone
        ? st.lesson.steps.length
        : (st.phase == TutorialPhase.stepCompleted ||
                st.phase == TutorialPhase.visualizingEffect
            ? st.stepIndex + 1
            : st.stepIndex);

    final now = DateTime.now();
    await db.upsertLessonProgress(
      LessonProgressesCompanion(
        id: drift.Value(progressId),
        lessonId: drift.Value(st.lesson.id),
        lastServerId: drift.Value(_server?.id),
        status: drift.Value(isDone ? 'completed' : 'in_progress'),
        currentStepIndex: drift.Value(st.stepIndex),
        completedStepsCount: drift.Value(completedSteps),
        totalStepsCount: drift.Value(st.lesson.steps.length),
        totalTimeSeconds: drift.Value(
          (existing?.totalTimeSeconds ?? 0) + _sessionStopwatch.elapsed.inSeconds,
        ),
        startedAt: drift.Value(existing?.startedAt ?? now),
        completedAt: drift.Value(isDone ? now : existing?.completedAt),
        updatedAt: drift.Value(now),
      ),
    );
    _sessionStopwatch
      ..reset()
      ..start();

    if (attemptStepId != null && attemptCmd != null) {
      final passed = st.phase == TutorialPhase.stepCompleted ||
          st.phase == TutorialPhase.visualizingEffect ||
          st.phase == TutorialPhase.lessonCompleted;
      await db.recordStepAttempt(
        lessonProgressId: progressId,
        stepId: attemptStepId,
        executedCommand: attemptCmd,
        passed: passed,
        hintsUsed: st.hintsRevealed,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final fontSize = ref.watch(terminalFontSizeProvider);
    final st = _tutorialState;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _lesson?.title ?? '加载课程...',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
            if (_server != null)
              Row(
                children: [
                  _ConnectionDot(state: _connState),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '${_server!.username}@${_server!.host}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontFamily: 'monospace',
                        color: Colors.white60,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
          ],
        ),
        actions: [
          if (st?.latestEffect != null)
            IconButton(
              tooltip: '查看命令效果',
              icon: const Icon(Icons.auto_awesome_rounded, color: AppTheme.accentGreen),
              onPressed: () => _openEffectSheet(st!),
            ),
          PopupMenuButton<String>(
            onSelected: (action) {
              if (action == 'reconnect') {
                unawaited(_connectAndStartLab(isReconnect: true));
              } else if (action == 'reset') {
                unawaited(_resetLabEnvironment());
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'reconnect', child: Text('重新连接 SSH')),
              PopupMenuItem(value: 'reset', child: Text('重置本课练习环境')),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: st?.progressRatio ?? 0,
            minHeight: 3,
            backgroundColor: const Color(0xFF2D334A),
            valueColor: const AlwaysStoppedAnimation(AppTheme.accentGreen),
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final totalHeight = constraints.maxHeight;
          final guideHeight = (totalHeight * _splitRatio).clamp(130.0, totalHeight - 180.0);

          return Column(
            children: [
              // Upper pane: step tutorial guide
              SizedBox(
                height: guideHeight,
                child: _buildGuidePane(st),
              ),

              // Resizable drag divider
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragUpdate: (details) {
                  setState(() {
                    _splitRatio = ((guideHeight + details.delta.dy) / totalHeight)
                        .clamp(0.22, 0.65);
                  });
                },
                child: Container(
                  height: 18,
                  color: const Color(0xFF1F2335),
                  alignment: Alignment.center,
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),

              // Step completion floating bar
              if (st != null &&
                  (st.phase == TutorialPhase.stepCompleted ||
                      st.phase == TutorialPhase.visualizingEffect))
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  color: AppTheme.accentGreen.withValues(alpha: 0.14),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: AppTheme.accentGreen, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          st.feedbackMessage ?? st.currentStep.successMessage,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.accentGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (st.latestEffect != null)
                        TextButton(
                          onPressed: () => _openEffectSheet(st),
                          child: const Text('看效果'),
                        ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.accentGreen,
                          foregroundColor: const Color(0xFF13151F),
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () => unawaited(_advanceStep()),
                        child: Text(st.isLastStep ? '完成' : '下一步'),
                      ),
                    ],
                  ),
                ),

              // Lower pane: real xterm terminal
              Expanded(
                child: Container(
                  color: AppTheme.terminalBg,
                  child: MobileTerminalInput(
                    terminal: _terminal,
                    focusNode: _terminalFocusNode,
                    autofocus: true,
                    child: TerminalView(
                      _terminal,
                      controller: _terminalController,
                      focusNode: _terminalFocusNode,
                      theme: AppTheme.tokyoNightTerminalTheme,
                      textStyle: TerminalStyle(
                        fontSize: fontSize,
                        fontFamily: 'monospace',
                      ),
                      hardwareKeyboardOnly: true,
                      autofocus: true,
                      padding: const EdgeInsets.all(8),
                    ),
                  ),
                ),
              ),

              // Mobile Linux shortcut keyboard bar
              LinuxAccessoryKeyboard(
                ctrlActive: _ctrlActive,
                onToggleCtrl: () => setState(() => _ctrlActive = !_ctrlActive),
                onSendSequence: _handleTerminalOutput,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGuidePane(TutorialState? st) {
    if (_connectionError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: AppTheme.accentRed, size: 32),
              const SizedBox(height: 8),
              Text(
                _connectionError!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => unawaited(_connectAndStartLab()),
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('重试连接'),
              ),
            ],
          ),
        ),
      );
    }

    if (st == null || st.phase == TutorialPhase.preparingLab) {
      return const Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text('正在准备远端沙盒练习目录与初始素材...'),
          ],
        ),
      );
    }

    final step = st.currentStep;
    return Container(
      color: const Color(0xFF161822),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.accentCyan.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '步骤 ${st.stepIndex + 1} / ${st.lesson.steps.length}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.accentCyan,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  step.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            step.instruction,
            style: const TextStyle(fontSize: 13, height: 1.45),
          ),
          if (step.commandSyntax != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.terminalBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF2D334A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        step.commandSyntax!.command,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.accentGreen,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          step.commandSyntax!.summary,
                          style: const TextStyle(fontSize: 11, color: Colors.white60),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (step.commandSyntax!.parts.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final part in step.commandSyntax!.parts)
                          Text(
                            '${part.token}: ${part.desc}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white70,
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (st.feedbackMessage != null &&
              st.phase == TutorialPhase.awaitingAction) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.accentAmber.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.accentAmber.withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.lightbulb_outline,
                    size: 16,
                    color: AppTheme.accentAmber,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      st.feedbackMessage!,
                      style: const TextStyle(fontSize: 12, color: AppTheme.accentAmber),
                    ),
                  ),
                  if (st.isOffWorkingDir)
                    TextButton(
                      onPressed: () => unawaited(_returnToExpectedDir()),
                      child: const Text('回到目录'),
                    ),
                ],
              ),
            ),
          ],
          if (st.hintsRevealed > 0) ...[
            const SizedBox(height: 8),
            for (var i = 0; i < st.hintsRevealed && i < step.hints.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '💡 提示 ${i + 1}：${step.hints[i]}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFFBB9AF7)),
                ),
              ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (st.hintsRevealed < step.hints.length)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () {
                    if (_engine != null) {
                      setState(() => _tutorialState = _engine!.revealNextHint());
                    }
                  },
                  icon: const Icon(Icons.tips_and_updates_outlined, size: 15),
                  label: Text('提示 (${st.hintsRevealed}/${step.hints.length})'),
                ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: _connState == _ConnectionBadgeState.connected
                    ? () => _fillExampleCommand(step.exampleCommand)
                    : null,
                icon: const Icon(Icons.keyboard_return_rounded, size: 15),
                label: const Text('填入示范命令'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConnectionDot extends StatelessWidget {
  const _ConnectionDot({required this.state});

  final _ConnectionBadgeState state;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _ConnectionBadgeState.connected => AppTheme.accentGreen,
      _ConnectionBadgeState.connecting ||
      _ConnectionBadgeState.reconnecting =>
        AppTheme.accentAmber,
      _ConnectionBadgeState.disconnected => AppTheme.accentRed,
    };

    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
