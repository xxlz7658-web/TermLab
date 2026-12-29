import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termlab/app/providers.dart';
import 'package:termlab/app/theme/app_theme.dart';
import 'package:termlab/core/database/app_database.dart';
import 'package:termlab/core/ssh/ssh_transport.dart';
import 'package:termlab/features/servers/data/server_repository.dart';
import 'package:termlab/features/servers/presentation/host_key_dialog.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fontSize = ref.watch(terminalFontSizeProvider);
    final safetyEnabled = ref.watch(safetyGuardEnabledProvider);
    final servers = ref.watch(serversStreamProvider).asData?.value ?? const [];
    final activeId = ref.watch(activeServerIdProvider);
    final activeServer = servers.isEmpty
        ? null
        : servers.firstWhere(
            (s) => s.id == activeId,
            orElse: () => servers.first,
          );

    return Scaffold(
      appBar: AppBar(title: const Text('设置与安全')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '终端显示',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('终端字号'),
                      const Spacer(),
                      Text(
                        '${fontSize.toStringAsFixed(0)} px',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          color: AppTheme.accentCyan,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: fontSize,
                    min: 10,
                    max: 22,
                    divisions: 12,
                    onChanged: (v) =>
                        ref.read(terminalFontSizeProvider.notifier).setFontSize(v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('高危命令安全拦截'),
                  subtitle: const Text(
                    '自动拦截 rm -rf /、mkfs、Fork 炸弹等高危指令，保护真实服务器安全',
                  ),
                  value: safetyEnabled,
                  onChanged: (v) =>
                      ref.read(safetyGuardEnabledProvider.notifier).toggle(v),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.cleaning_services_outlined,
                    color: AppTheme.accentAmber,
                  ),
                  title: const Text('清理远端沙盒练习目录'),
                  subtitle: Text(
                    activeServer != null
                        ? '将清理 ${activeServer.name} 上的 ~/.termlab/labs'
                        : '请先添加并选择一台服务器',
                  ),
                  enabled: activeServer != null,
                  onTap: activeServer == null
                      ? null
                      : () => _cleanupRemoteLabs(context, ref, activeServer),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline, color: AppTheme.accentCyan),
              title: Text('关于 TermLab'),
              subtitle: Text(
                '纯直连 SSH 交互式 Linux 教学应用 · 支持双通道自动校验与命令效果可视化。',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _cleanupRemoteLabs(
    BuildContext context,
    WidgetRef ref,
    ServerProfile server,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('清理练习目录？'),
        content: Text(
          '将连接 ${server.name} 并安全删除 ~/.termlab/labs 目录下的所有练习文件，不会影响服务器上的其他数据。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('确认清理'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;

    final repo = ref.read(serverRepositoryProvider);
    String? promptPassword;
    if (ServerRepository.authModeFromDb(server.authType) ==
        SshAuthMode.passwordPrompt) {
      promptPassword = await showPasswordPromptDialog(
        context,
        serverLabel: '${server.host}:${server.port}',
        username: server.username,
      );
      if (promptPassword == null) return;
    }

    final transport = ref.read(sshTransportFactoryProvider)();
    try {
      final config = await repo.buildConnectionConfig(
        server,
        promptPasswordOverride: promptPassword,
      );
      await transport.connect(
        config,
        onHostKeyPrompt: (req) => context.mounted
            ? showHostKeyVerificationDialog(context, req)
            : Future.value(false),
      );
      final ok = await repo.cleanupRemoteLabs(transport);
      await transport.disconnect();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? '远端练习目录已清理完成！' : '清理未成功，请检查权限。'),
        ),
      );
    } catch (e) {
      await transport.disconnect();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.accentRed,
          content: Text('清理失败：$e'),
        ),
      );
    }
  }
}
