import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:termlab/app/providers.dart';
import 'package:termlab/app/theme/app_theme.dart';
import 'package:termlab/core/database/app_database.dart';
import 'package:termlab/features/workspace/domain/models/lesson_models.dart';

class CoursesPage extends ConsumerWidget {
  const CoursesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(courseCatalogProvider);
    final serversAsync = ref.watch(serversStreamProvider);
    final progressAsync = ref.watch(lessonProgressMapProvider);
    final activeServerId = ref.watch(activeServerIdProvider);

    final servers = serversAsync.asData?.value ?? const <ServerProfile>[];
    final activeServer = servers.isEmpty
        ? null
        : servers.firstWhere(
            (s) => s.id == activeServerId,
            orElse: () => servers.first,
          );

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.terminal_rounded, color: AppTheme.accentGreen),
            SizedBox(width: 8),
            Text('TermLab · Linux 实操课堂'),
          ],
        ),
      ),
      body: catalogAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('加载课程失败：$err')),
        data: (catalog) {
          final progressMap =
              progressAsync.asData?.value ?? const <String, LessonProgress>{};
          final completedCount = progressMap.values
              .where((p) => p.status == 'completed')
              .length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              _ActiveServerBanner(
                server: activeServer,
                totalLessons: catalog.allLessons.length,
                completedLessons: completedCount,
                onSwitchServer: () => context.go('/servers'),
              ),
              const SizedBox(height: 16),
              for (final module in catalog.modules) ...[
                _ModuleHeader(module: module),
                const SizedBox(height: 8),
                for (final lesson in catalog.lessonsByModule[module.id] ?? const <Lesson>[])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _LessonCard(
                      lesson: lesson,
                      progress: progressMap[lesson.id],
                      onTap: () => _openLesson(
                        context,
                        ref,
                        lesson: lesson,
                        activeServer: activeServer,
                        allServers: servers,
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _openLesson(
    BuildContext context,
    WidgetRef ref, {
    required Lesson lesson,
    required ServerProfile? activeServer,
    required List<ServerProfile> allServers,
  }) async {
    if (activeServer == null) {
      final goAdd = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('需要先连接一台 Linux 服务器'),
          content: Text(
            '课程「${lesson.title}」将在真实的 Linux 服务器沙盒目录中执行命令并自动校验结果。\n\n请先前往「服务器」页面添加你的主机。',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('稍后再说'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('去添加服务器'),
            ),
          ],
        ),
      );
      if (goAdd == true && context.mounted) {
        context.go('/servers');
      }
      return;
    }

    ref.read(activeServerIdProvider.notifier).select(activeServer.id);
    if (context.mounted) {
      context.push('/workspace/${lesson.id}?serverId=${activeServer.id}');
    }
  }
}

class _ActiveServerBanner extends StatelessWidget {
  const _ActiveServerBanner({
    required this.server,
    required this.totalLessons,
    required this.completedLessons,
    required this.onSwitchServer,
  });

  final ServerProfile? server;
  final int totalLessons;
  final int completedLessons;
  final VoidCallback onSwitchServer;

  @override
  Widget build(BuildContext context) {
    final ratio = totalLessons == 0 ? 0.0 : completedLessons / totalLessons;

    return Card(
      color: const Color(0xFF1A2033),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  server != null ? Icons.cloud_done_outlined : Icons.cloud_off,
                  color: server != null
                      ? AppTheme.accentGreen
                      : AppTheme.accentAmber,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    server != null
                        ? '目标服务器：${server!.name} (${server!.username}@${server!.host})'
                        : '尚未配置 SSH 服务器（点击右侧添加）',
                    style: const TextStyle(fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: onSwitchServer,
                  child: Text(server != null ? '切换' : '配置'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  '总体学习进度：$completedLessons / $totalLessons 课',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
                const Spacer(),
                Text(
                  '${(ratio * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.accentCyan,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                backgroundColor: const Color(0xFF2D334A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleHeader extends StatelessWidget {
  const _ModuleHeader({required this.module});

  final CourseModuleMeta module;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          module.title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.accentCyan,
              ),
        ),
        if (module.description.isNotEmpty)
          Text(
            module.description,
            style: const TextStyle(fontSize: 12, color: Colors.white60),
          ),
      ],
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.progress,
    required this.onTap,
  });

  final Lesson lesson;
  final LessonProgress? progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isCompleted = progress?.status == 'completed';
    final isInProgress = progress?.status == 'in_progress';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isCompleted
                        ? Icons.check_circle_rounded
                        : (isInProgress
                            ? Icons.play_circle_outline_rounded
                            : Icons.radio_button_unchecked_rounded),
                    color: isCompleted
                        ? AppTheme.accentGreen
                        : (isInProgress
                            ? AppTheme.accentAmber
                            : Colors.white38),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lesson.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          lesson.subtitle,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.white38),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final cmd in lesson.commandsCovered)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.terminalBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF2D334A)),
                      ),
                      child: Text(
                        cmd,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          color: AppTheme.accentGreen,
                        ),
                      ),
                    ),
                  Text(
                    '· ${lesson.steps.length} 步 · 约 ${lesson.estimatedMinutes} 分钟',
                    style: const TextStyle(fontSize: 11, color: Colors.white54),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
