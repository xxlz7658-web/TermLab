import 'package:material_ui/material_ui.dart';
import 'package:termlab/app/theme/app_theme.dart';
import 'package:termlab/features/workspace/domain/effect_diff_engine.dart';

/// Visualizes the tangible outcome of a Linux command (directory tree diff,
/// permission matrix, file content diff, highlighted output, or path change).
class EffectVisualizerCard extends StatelessWidget {
  const EffectVisualizerCard({
    super.key,
    required this.effect,
    this.onContinue,
    this.continueLabel = '继续下一步',
  });

  final EffectVisualizationResult effect;
  final VoidCallback? onContinue;
  final String continueLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1D2B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppTheme.accentGreen,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _titleFor(effect),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Flexible(
              child: SingleChildScrollView(
                child: _buildBody(context, effect),
              ),
            ),
            if (effect.caption.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                effect.caption,
                style: const TextStyle(fontSize: 13, color: Colors.white70),
              ),
            ],
            if (onContinue != null) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onContinue,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: Text(continueLabel),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _titleFor(EffectVisualizationResult effect) {
    switch (effect) {
      case FsTreeDiffEffect():
        return '命令效果：目录结构变化';
      case PermissionMatrixEffect():
        return '命令效果：文件权限矩阵';
      case FileContentDiffEffect():
        return '命令效果：文件内容变化';
      case OutputHighlightEffect():
        return '命令效果：关键输出解析';
      case PathBreadcrumbEffect():
        return '命令效果：当前路径定位';
    }
  }

  Widget _buildBody(BuildContext context, EffectVisualizationResult effect) {
    switch (effect) {
      case FsTreeDiffEffect():
        return _FsTreeView(effect: effect);
      case PermissionMatrixEffect():
        return _PermissionMatrixView(effect: effect);
      case FileContentDiffEffect():
        return _FileDiffView(effect: effect);
      case OutputHighlightEffect():
        return _OutputHighlightView(effect: effect);
      case PathBreadcrumbEffect():
        return _PathBreadcrumbView(effect: effect);
    }
  }
}

class _FsTreeView extends StatelessWidget {
  const _FsTreeView({required this.effect});

  final FsTreeDiffEffect effect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.terminalBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF2D334A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.folder_open, size: 16, color: AppTheme.accentCyan),
              const SizedBox(width: 6),
              Text(
                '${effect.rootLabel}/',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentCyan,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (effect.items.isEmpty)
            const Text(
              '  (空目录)',
              style: TextStyle(fontFamily: 'monospace', color: Colors.white54),
            ),
          for (final item in effect.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(
                    item.isDirectory
                        ? Icons.folder_rounded
                        : Icons.description_outlined,
                    size: 16,
                    color: _colorFor(item.change),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.isDirectory ? '${item.relativePath}/' : item.relativePath,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        color: _colorFor(item.change),
                        decoration: item.change == FsChangeKind.removed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                  if (item.change != FsChangeKind.unchanged)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: _colorFor(item.change).withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.change == FsChangeKind.added ? '+ 新增' : '- 已删除',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _colorFor(item.change),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Color _colorFor(FsChangeKind kind) {
    switch (kind) {
      case FsChangeKind.added:
        return AppTheme.accentGreen;
      case FsChangeKind.removed:
        return AppTheme.accentRed;
      case FsChangeKind.unchanged:
        return Colors.white70;
    }
  }
}

class _PermissionMatrixView extends StatelessWidget {
  const _PermissionMatrixView({required this.effect});

  final PermissionMatrixEffect effect;

  @override
  Widget build(BuildContext context) {
    final after = effect.after;
    final before = effect.before;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.terminalBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF2D334A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                effect.targetFile,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentCyan,
                ),
              ),
              const Spacer(),
              if (before != null && before.octal != after.octal) ...[
                Text(
                  '${before.octal} → ',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: Colors.white54,
                  ),
                ),
              ],
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.accentGreen.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${after.octal} (${after.raw})',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: AppTheme.accentGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(1.5),
              1: FlexColumnWidth(1),
              2: FlexColumnWidth(1),
              3: FlexColumnWidth(1),
            },
            children: [
              const TableRow(
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 6),
                    child: Text('角色', style: TextStyle(fontSize: 12, color: Colors.white54)),
                  ),
                  Center(child: Text('读 (r)', style: TextStyle(fontSize: 12, color: Colors.white54))),
                  Center(child: Text('写 (w)', style: TextStyle(fontSize: 12, color: Colors.white54))),
                  Center(child: Text('执行 (x)', style: TextStyle(fontSize: 12, color: Colors.white54))),
                ],
              ),
              _permRow('所有者 (u)', after.ownerRead, after.ownerWrite, after.ownerExec),
              _permRow('所属组 (g)', after.groupRead, after.groupWrite, after.groupExec),
              _permRow('其他人 (o)', after.otherRead, after.otherWrite, after.otherExec),
            ],
          ),
        ],
      ),
    );
  }

  TableRow _permRow(String label, bool r, bool w, bool x) {
    Widget cell(bool on) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Center(
            child: Icon(
              on ? Icons.check_circle_rounded : Icons.remove_circle_outline,
              size: 18,
              color: on ? AppTheme.accentGreen : Colors.white24,
            ),
          ),
        );

    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
        cell(r),
        cell(w),
        cell(x),
      ],
    );
  }
}

class _FileDiffView extends StatelessWidget {
  const _FileDiffView({required this.effect});

  final FileContentDiffEffect effect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.terminalBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF2D334A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            effect.targetFile,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              color: AppTheme.accentCyan,
            ),
          ),
          const SizedBox(height: 6),
          for (final line in effect.lines)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              color: line.kind == 'added'
                  ? AppTheme.accentGreen.withValues(alpha: 0.14)
                  : (line.kind == 'removed'
                      ? AppTheme.accentRed.withValues(alpha: 0.14)
                      : Colors.transparent),
              child: Text(
                '${line.kind == 'added' ? '+' : (line.kind == 'removed' ? '-' : ' ')} ${line.text}',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: line.kind == 'added'
                      ? AppTheme.accentGreen
                      : (line.kind == 'removed'
                          ? AppTheme.accentRed
                          : Colors.white70),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OutputHighlightView extends StatelessWidget {
  const _OutputHighlightView({required this.effect});

  final OutputHighlightEffect effect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.terminalBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF2D334A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (effect.outputLines.isEmpty)
            const Text(
              '(命令已执行完毕，无额外输出)',
              style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.white54),
            ),
          for (final line in effect.outputLines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 1.5),
              child: _HighlightedLine(
                line: line,
                terms: effect.highlightTerms,
              ),
            ),
        ],
      ),
    );
  }
}

class _HighlightedLine extends StatelessWidget {
  const _HighlightedLine({required this.line, required this.terms});

  final String line;
  final List<String> terms;

  @override
  Widget build(BuildContext context) {
    if (terms.isEmpty) {
      return Text(
        line,
        style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
      );
    }

    final escaped = terms.where((t) => t.isNotEmpty).map(RegExp.escape).join('|');
    if (escaped.isEmpty) {
      return Text(
        line,
        style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
      );
    }

    final regex = RegExp(escaped);
    final spans = <TextSpan>[];
    var start = 0;
    for (final match in regex.allMatches(line)) {
      if (match.start > start) {
        spans.add(TextSpan(text: line.substring(start, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(0),
          style: TextStyle(
            color: AppTheme.accentAmber,
            backgroundColor: AppTheme.accentAmber.withValues(alpha: 0.18),
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      start = match.end;
    }
    if (start < line.length) {
      spans.add(TextSpan(text: line.substring(start)));
    }

    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 12,
          color: Color(0xFFC0CAF5),
        ),
        children: spans,
      ),
    );
  }
}

class _PathBreadcrumbView extends StatelessWidget {
  const _PathBreadcrumbView({required this.effect});

  final PathBreadcrumbEffect effect;

  @override
  Widget build(BuildContext context) {
    final segments = effect.afterPath
        .split('/')
        .where((s) => s.isNotEmpty)
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.terminalBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF2D334A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (effect.beforePath != effect.afterPath) ...[
            Text(
              '之前：${effect.beforePath}',
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                color: Colors.white54,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Wrap(
            spacing: 4,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                '/',
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: Colors.white54,
                ),
              ),
              for (var i = 0; i < segments.length; i++) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: i == segments.length - 1
                        ? AppTheme.accentGreen.withValues(alpha: 0.2)
                        : const Color(0xFF24283B),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: i == segments.length - 1
                          ? AppTheme.accentGreen
                          : const Color(0xFF2D334A),
                    ),
                  ),
                  child: Text(
                    segments[i],
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: i == segments.length - 1
                          ? AppTheme.accentGreen
                          : Colors.white70,
                      fontWeight: i == segments.length - 1
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
                if (i < segments.length - 1)
                  const Icon(Icons.chevron_right, size: 14, color: Colors.white38),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
