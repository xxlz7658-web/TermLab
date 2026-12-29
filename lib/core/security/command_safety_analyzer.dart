enum CommandRiskLevel {
  safe,
  notice,
  high,
  critical,
}

class CommandSafetyResult {
  const CommandSafetyResult({
    required this.level,
    this.reason,
    this.matchedRuleId,
  });

  const CommandSafetyResult.safe() : this(level: CommandRiskLevel.safe);

  final CommandRiskLevel level;
  final String? reason;
  final String? matchedRuleId;

  bool get isSafe => level == CommandRiskLevel.safe;
  bool get isBlocked => level == CommandRiskLevel.critical;
  bool get requiresConfirmation =>
      level == CommandRiskLevel.high || level == CommandRiskLevel.notice;
}

class _SafetyRule {
  const _SafetyRule({
    required this.id,
    required this.level,
    required this.pattern,
    required this.reason,
  });

  final String id;
  final CommandRiskLevel level;
  final RegExp pattern;
  final String reason;
}

/// Client-side guardrail that inspects pending shell commands before they are
/// sent over SSH to the user's real Linux server.
class CommandSafetyAnalyzer {
  CommandSafetyAnalyzer();

  static final List<_SafetyRule> _rules = [
    // Critical: destructive root/home deletion
    _SafetyRule(
      id: 'rm_root_or_home',
      level: CommandRiskLevel.critical,
      pattern: RegExp(
        r'(^|[;&|]\s*)(sudo\s+)?rm\s+[^\n]*(-[a-zA-Z]*[rf][a-zA-Z]*|--recursive|--force|--no-preserve-root)[^\n]*\s+(/(\*)?|~(/(\*)?)?|\$HOME(/(\*)?)?|\.\.?/?)(\s|$|[;&|])',
      ),
      reason: '检测到极高风险的递归/强制删除系统根目录、家目录或上级目录命令，已自动拦截以保护你的服务器。',
    ),
    // Critical: fork bomb
    _SafetyRule(
      id: 'fork_bomb',
      level: CommandRiskLevel.critical,
      pattern: RegExp(r':\s*\(\s*\)\s*\{.*:\s*\|\s*:.*&.*\}'),
      reason: '检测到 Fork 炸弹命令，会导致服务器进程耗尽并死机，已强制拦截。',
    ),
    // Critical: disk formatting / raw device overwrite
    _SafetyRule(
      id: 'disk_format_or_dd',
      level: CommandRiskLevel.critical,
      pattern: RegExp(
        r'(^|[;&|]\s*)(sudo\s+)?(mkfs(\.[a-z0-9]+)?|fdisk|parted|wipefs)\b|dd\s+[^\n]*of=/dev/(sd|vd|nvme|hd|xvd|mmcblk)',
      ),
      reason: '检测到磁盘格式化或底层块设备写入命令，可能造成不可逆的数据丢失，已强制拦截。',
    ),
    // Critical: recursive 777 or chown on root
    _SafetyRule(
      id: 'recursive_root_perm',
      level: CommandRiskLevel.critical,
      pattern: RegExp(
        r'(^|[;&|]\s*)(sudo\s+)?(chmod|chown)\s+[^\n]*(-R|--recursive)[^\n]*\s+/(\s|$|[;&|])',
      ),
      reason: '对根目录 `/` 执行递归权限或属主修改会破坏系统安全与服务运行，已强制拦截。',
    ),
    // High: power management
    _SafetyRule(
      id: 'power_control',
      level: CommandRiskLevel.high,
      pattern: RegExp(
        r'(^|[;&|]\s*)(sudo\s+)?(shutdown|reboot|poweroff|halt|init\s+[06])\b',
      ),
      reason: '该命令会关闭或重启你的远程服务器，导致 SSH 连接中断。本课程不需要执行此操作。',
    ),
    // High: kill all processes
    _SafetyRule(
      id: 'kill_all',
      level: CommandRiskLevel.high,
      pattern: RegExp(r'(^|[;&|]\s*)(sudo\s+)?(kill\s+-9\s+-1|killall\b)'),
      reason: '该命令可能终止关键系统进程或当前 SSH 会话，请确认是否确实需要执行。',
    ),
    // High: pipe remote script directly into shell
    _SafetyRule(
      id: 'pipe_to_shell',
      level: CommandRiskLevel.high,
      pattern: RegExp(r'(curl|wget)\s+[^\n]*\|\s*(sudo\s+)?(ba)?sh\b'),
      reason: '直接通过管道执行远程脚本存在安全隐患，建议先下载审查后再执行。',
    ),
    // High: sudo elevation
    _SafetyRule(
      id: 'sudo_usage',
      level: CommandRiskLevel.high,
      pattern: RegExp(r'(^|[;&|]\s*)sudo\s+'),
      reason: '当前命令请求管理员（sudo）权限。基础教程均在普通用户沙盒内完成，通常无需提权。',
    ),
  ];

  /// Evaluates [commandLine] and returns the highest-severity safety match.
  /// If [currentWorkingDir] and [labRootDir] are provided, modifying commands
  /// run outside the lab sandbox trigger a [CommandRiskLevel.notice].
  CommandSafetyResult analyze(
    String commandLine, {
    String? currentWorkingDir,
    String? labRootDir,
  }) {
    final trimmed = commandLine.trim();
    if (trimmed.isEmpty) {
      return const CommandSafetyResult.safe();
    }

    for (final rule in _rules) {
      if (rule.pattern.hasMatch(trimmed)) {
        return CommandSafetyResult(
          level: rule.level,
          reason: rule.reason,
          matchedRuleId: rule.id,
        );
      }
    }

    // Notice if executing destructive file commands outside the lab directory.
    if (currentWorkingDir != null &&
        labRootDir != null &&
        labRootDir.isNotEmpty &&
        !_isInsideLab(currentWorkingDir, labRootDir)) {
      final outsideModify = RegExp(r'(^|[;&|]\s*)(rm|mv)\s+');
      if (outsideModify.hasMatch(trimmed)) {
        return CommandSafetyResult(
          level: CommandRiskLevel.notice,
          matchedRuleId: 'outside_sandbox_modify',
          reason: '你当前位于练习沙盒目录之外（$currentWorkingDir），执行删除或移动可能影响服务器其他文件。确认继续吗？',
        );
      }
    }

    return const CommandSafetyResult.safe();
  }

  bool _isInsideLab(String cwd, String labRoot) {
    final normalizedCwd = cwd.endsWith('/') && cwd.length > 1
        ? cwd.substring(0, cwd.length - 1)
        : cwd;
    final normalizedRoot = labRoot.endsWith('/') && labRoot.length > 1
        ? labRoot.substring(0, labRoot.length - 1)
        : labRoot;
    return normalizedCwd == normalizedRoot ||
        normalizedCwd.startsWith('$normalizedRoot/');
  }
}
