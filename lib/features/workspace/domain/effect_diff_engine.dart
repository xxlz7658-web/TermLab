import 'package:path/path.dart' as p;
import 'package:termlab/core/ssh/ssh_transport.dart';
import 'package:termlab/core/utils/ansi_parser.dart';
import 'package:termlab/features/workspace/domain/models/lesson_models.dart';

/// Raw baseline snapshot captured before a learner runs a step's command.
class EffectBaselineSnapshot {
  const EffectBaselineSnapshot({
    this.fsEntries = const {},
    this.fileLines = const [],
    this.permissionString,
    this.cwd = '',
  });

  /// Map of relative path -> type (`d` = directory, `f` = file, `l` = symlink).
  final Map<String, String> fsEntries;
  final List<String> fileLines;
  final String? permissionString;
  final String cwd;
}

enum FsChangeKind { unchanged, added, removed }

class FsTreeItem {
  const FsTreeItem({
    required this.relativePath,
    required this.isDirectory,
    required this.change,
  });

  final String relativePath;
  final bool isDirectory;
  final FsChangeKind change;
}

class PermissionBits {
  const PermissionBits({
    required this.raw,
    required this.octal,
    required this.ownerRead,
    required this.ownerWrite,
    required this.ownerExec,
    required this.groupRead,
    required this.groupWrite,
    required this.groupExec,
    required this.otherRead,
    required this.otherWrite,
    required this.otherExec,
  });

  /// Parses an `ls -ld` mode string such as `-rwxr-xr-x` or `drwxr-x---`.
  factory PermissionBits.parse(String mode) {
    final trimmed = mode.trim();
    final chars = trimmed.length >= 10
        ? trimmed.substring(1, 10)
        : trimmed.padRight(9, '-').substring(0, 9);

    final oR = chars[0] == 'r';
    final oW = chars[1] == 'w';
    final oX = chars[2] == 'x' || chars[2] == 's';
    final gR = chars[3] == 'r';
    final gW = chars[4] == 'w';
    final gX = chars[5] == 'x' || chars[5] == 's';
    final tR = chars[6] == 'r';
    final tW = chars[7] == 'w';
    final tX = chars[8] == 'x' || chars[8] == 't';

    int toDigit(bool r, bool w, bool x) => (r ? 4 : 0) + (w ? 2 : 0) + (x ? 1 : 0);

    final octal =
        '${toDigit(oR, oW, oX)}${toDigit(gR, gW, gX)}${toDigit(tR, tW, tX)}';

    return PermissionBits(
      raw: trimmed.length >= 10 ? trimmed.substring(0, 10) : '-$chars',
      octal: octal,
      ownerRead: oR,
      ownerWrite: oW,
      ownerExec: oX,
      groupRead: gR,
      groupWrite: gW,
      groupExec: gX,
      otherRead: tR,
      otherWrite: tW,
      otherExec: tX,
    );
  }

  final String raw;
  final String octal;
  final bool ownerRead;
  final bool ownerWrite;
  final bool ownerExec;
  final bool groupRead;
  final bool groupWrite;
  final bool groupExec;
  final bool otherRead;
  final bool otherWrite;
  final bool otherExec;
}

class DiffLine {
  const DiffLine({required this.kind, required this.text});

  /// `added` | `removed` | `context`
  final String kind;
  final String text;
}

sealed class EffectVisualizationResult {
  const EffectVisualizationResult({required this.caption});
  final String caption;
}

class FsTreeDiffEffect extends EffectVisualizationResult {
  const FsTreeDiffEffect({
    required this.rootLabel,
    required this.items,
    required super.caption,
  });

  final String rootLabel;
  final List<FsTreeItem> items;
}

class PermissionMatrixEffect extends EffectVisualizationResult {
  const PermissionMatrixEffect({
    required this.targetFile,
    required this.after,
    this.before,
    required super.caption,
  });

  final String targetFile;
  final PermissionBits? before;
  final PermissionBits after;
}

class FileContentDiffEffect extends EffectVisualizationResult {
  const FileContentDiffEffect({
    required this.targetFile,
    required this.lines,
    required super.caption,
  });

  final String targetFile;
  final List<DiffLine> lines;
}

class OutputHighlightEffect extends EffectVisualizationResult {
  const OutputHighlightEffect({
    required this.outputLines,
    required this.highlightTerms,
    required super.caption,
  });

  final List<String> outputLines;
  final List<String> highlightTerms;
}

class PathBreadcrumbEffect extends EffectVisualizationResult {
  const PathBreadcrumbEffect({
    required this.beforePath,
    required this.afterPath,
    required super.caption,
  });

  final String beforePath;
  final String afterPath;
}

typedef EffectProbeRunner = Future<SshExecResult> Function(String command);

/// Captures before/after snapshots over the silent SSH Exec channel and builds
/// structured visualization cards showing what a Linux command changed.
class EffectDiffEngine {
  const EffectDiffEngine();

  Future<EffectBaselineSnapshot> captureBaseline({
    required EffectConfig? config,
    required String labRootDir,
    required String currentWorkingDir,
    required EffectProbeRunner probeRunner,
  }) async {
    if (config == null) {
      return EffectBaselineSnapshot(cwd: currentWorkingDir);
    }

    switch (config.type) {
      case 'fs_tree_diff':
        final target = _resolveTarget(labRootDir, config.targetPath);
        final entries = await _listFsEntries(target, probeRunner);
        return EffectBaselineSnapshot(
          fsEntries: entries,
          cwd: currentWorkingDir,
        );
      case 'permission_matrix':
        final target = _resolveTarget(labRootDir, config.targetPath);
        final perm = await _readPermissionString(target, probeRunner);
        return EffectBaselineSnapshot(
          permissionString: perm,
          cwd: currentWorkingDir,
        );
      case 'file_content_diff':
        final target = _resolveTarget(labRootDir, config.targetPath);
        final lines = await _readFileLines(target, probeRunner);
        return EffectBaselineSnapshot(
          fileLines: lines,
          cwd: currentWorkingDir,
        );
      default:
        return EffectBaselineSnapshot(cwd: currentWorkingDir);
    }
  }

  Future<EffectVisualizationResult?> computeEffect({
    required EffectConfig? config,
    required EffectBaselineSnapshot baseline,
    required String labRootDir,
    required String currentWorkingDir,
    required String cleanOutput,
    required EffectProbeRunner probeRunner,
  }) async {
    if (config == null) return null;

    switch (config.type) {
      case 'fs_tree_diff':
        final target = _resolveTarget(labRootDir, config.targetPath);
        final after = await _listFsEntries(target, probeRunner);
        return buildFsTreeDiff(
          rootLabel: p.posix.basename(target),
          before: baseline.fsEntries,
          after: after,
          caption: config.caption,
        );

      case 'permission_matrix':
        final target = _resolveTarget(labRootDir, config.targetPath);
        final afterPerm = await _readPermissionString(target, probeRunner);
        if (afterPerm == null || afterPerm.isEmpty) return null;
        return PermissionMatrixEffect(
          targetFile: config.targetPath ?? p.posix.basename(target),
          before: baseline.permissionString != null &&
                  baseline.permissionString!.isNotEmpty
              ? PermissionBits.parse(baseline.permissionString!)
              : null,
          after: PermissionBits.parse(afterPerm),
          caption: config.caption,
        );

      case 'file_content_diff':
        final target = _resolveTarget(labRootDir, config.targetPath);
        final afterLines = await _readFileLines(target, probeRunner);
        return buildFileContentDiff(
          targetFile: config.targetPath ?? p.posix.basename(target),
          beforeLines: baseline.fileLines,
          afterLines: afterLines,
          caption: config.caption,
        );

      case 'output_highlight':
        final lines = cleanOutput
            .split('\n')
            .map((e) => e.trimRight())
            .where((e) => e.isNotEmpty)
            .take(30)
            .toList();
        return OutputHighlightEffect(
          outputLines: lines,
          highlightTerms: config.highlightTerms,
          caption: config.caption,
        );

      case 'path_breadcrumb':
        return PathBreadcrumbEffect(
          beforePath: baseline.cwd.isEmpty ? labRootDir : baseline.cwd,
          afterPath: currentWorkingDir.isEmpty ? labRootDir : currentWorkingDir,
          caption: config.caption,
        );

      default:
        return null;
    }
  }

  /// Pure function computing directory tree diff (easy to unit-test).
  FsTreeDiffEffect buildFsTreeDiff({
    required String rootLabel,
    required Map<String, String> before,
    required Map<String, String> after,
    required String caption,
  }) {
    final allPaths = <String>{...before.keys, ...after.keys}.toList()..sort();
    final items = <FsTreeItem>[];
    for (final path in allPaths) {
      final inBefore = before.containsKey(path);
      final inAfter = after.containsKey(path);
      final type = after[path] ?? before[path] ?? 'f';
      final change = inAfter && !inBefore
          ? FsChangeKind.added
          : (!inAfter && inBefore ? FsChangeKind.removed : FsChangeKind.unchanged);
      items.add(
        FsTreeItem(
          relativePath: path,
          isDirectory: type == 'd',
          change: change,
        ),
      );
    }
    return FsTreeDiffEffect(
      rootLabel: rootLabel,
      items: items,
      caption: caption,
    );
  }

  /// Pure function computing line-level file content diff.
  FileContentDiffEffect buildFileContentDiff({
    required String targetFile,
    required List<String> beforeLines,
    required List<String> afterLines,
    required String caption,
  }) {
    final diffs = <DiffLine>[];
    final maxLen =
        beforeLines.length > afterLines.length ? beforeLines.length : afterLines.length;

    // Simple prefix/suffix & line-set diff suited for short teaching files.
    final beforeSet = beforeLines.toSet();
    final afterSet = afterLines.toSet();

    for (var i = 0; i < maxLen; i++) {
      if (i < beforeLines.length && !afterSet.contains(beforeLines[i])) {
        diffs.add(DiffLine(kind: 'removed', text: beforeLines[i]));
      }
      if (i < afterLines.length) {
        final line = afterLines[i];
        if (!beforeSet.contains(line)) {
          diffs.add(DiffLine(kind: 'added', text: line));
        } else {
          diffs.add(DiffLine(kind: 'context', text: line));
        }
      }
    }

    return FileContentDiffEffect(
      targetFile: targetFile,
      lines: diffs,
      caption: caption,
    );
  }

  Future<Map<String, String>> _listFsEntries(
    String targetAbsPath,
    EffectProbeRunner probeRunner,
  ) async {
    final escaped = shellEscape(targetAbsPath);
    // POSIX-compatible traversal bounded to depth 3 and 200 items.
    final cmd =
        'if [ -d $escaped ]; then cd $escaped && find . -maxdepth 3 -mindepth 1 | sort | head -n 200 | while IFS= read -r p; do if [ -d "\$p" ]; then printf "d:%s\\n" "\${p#./}"; else printf "f:%s\\n" "\${p#./}"; fi; done; fi';
    final res = await probeRunner(cmd);
    if (!res.isSuccess) return const {};
    final map = <String, String>{};
    for (final raw in res.stdout.split('\n')) {
      final line = raw.trim();
      if (line.length < 3 || line[1] != ':') continue;
      map[line.substring(2)] = line[0];
    }
    return map;
  }

  Future<String?> _readPermissionString(
    String targetAbsPath,
    EffectProbeRunner probeRunner,
  ) async {
    final escaped = shellEscape(targetAbsPath);
    final res = await probeRunner("ls -ld $escaped 2>/dev/null | awk '{print \$1}'");
    if (!res.isSuccess) return null;
    final trimmed = res.stdout.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<List<String>> _readFileLines(
    String targetAbsPath,
    EffectProbeRunner probeRunner,
  ) async {
    final escaped = shellEscape(targetAbsPath);
    final res = await probeRunner(
      'if [ -f $escaped ]; then head -c 10240 $escaped; fi',
    );
    if (!res.isSuccess || res.stdout.isEmpty) return const [];
    return res.stdout.split('\n');
  }

  String _resolveTarget(String labRootDir, String? targetPath) {
    if (targetPath == null || targetPath.isEmpty || targetPath == '.') {
      return p.posix.normalize(labRootDir);
    }
    return p.posix.normalize(p.posix.join(labRootDir, targetPath));
  }
}
