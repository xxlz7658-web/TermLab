import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termlab/app/providers.dart';
import 'package:termlab/app/theme/app_theme.dart';
import 'package:termlab/core/database/app_database.dart';
import 'package:termlab/core/ssh/ssh_transport.dart';
import 'package:termlab/features/servers/data/server_repository.dart';
import 'package:termlab/features/servers/presentation/host_key_dialog.dart';

class ServersPage extends ConsumerWidget {
  const ServersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serversAsync = ref.watch(serversStreamProvider);
    final activeServerId = ref.watch(activeServerIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('我的 Linux 服务器'),
        actions: [
          IconButton(
            tooltip: '添加服务器',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _openServerEditor(context, ref),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openServerEditor(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('添加服务器'),
      ),
      body: serversAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('加载服务器列表失败：$err')),
        data: (servers) {
          if (servers.isEmpty) {
            return _EmptyServerView(
              onAdd: () => _openServerEditor(context, ref),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: servers.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final server = servers[index];
              final isActive = activeServerId == server.id ||
                  (activeServerId == null && index == 0);

              return _ServerCard(
                server: server,
                isActive: isActive,
                onSelect: () {
                  ref.read(activeServerIdProvider.notifier).select(server.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('已设为默认练习服务器：${server.name}')),
                  );
                },
                onTest: () => _testConnection(context, ref, server),
                onEdit: () => _openServerEditor(context, ref, existing: server),
                onDelete: () => _confirmDelete(context, ref, server),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openServerEditor(
    BuildContext context,
    WidgetRef ref, {
    ServerProfile? existing,
  }) async {
    final savedId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ServerEditorSheet(existing: existing),
    );
    if (savedId != null) {
      ref.read(activeServerIdProvider.notifier).select(savedId);
    }
  }

  Future<void> _testConnection(
    BuildContext context,
    WidgetRef ref,
    ServerProfile server,
  ) async {
    final repo = ref.read(serverRepositoryProvider);
    final authMode = ServerRepository.authModeFromDb(server.authType);
    String? promptPassword;

    if (authMode == SshAuthMode.passwordPrompt) {
      promptPassword = await showPasswordPromptDialog(
        context,
        serverLabel: '${server.host}:${server.port}',
        username: server.username,
      );
      if (promptPassword == null) return;
    }

    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Expanded(child: Text('正在通过 SSH 连接并进行环境预检...')),
          ],
        ),
      ),
    );

    final transport = ref.read(sshTransportFactoryProvider)();
    try {
      final config = await repo.buildConnectionConfig(
        server,
        promptPasswordOverride: promptPassword,
      );
      await transport.connect(
        config,
        onHostKeyPrompt: (req) {
          if (!context.mounted) return Future.value(false);
          return showHostKeyVerificationDialog(context, req);
        },
      );
      final report = await repo.runPreFlight(
        transport,
        persistServerId: server.id,
      );
      await transport.disconnect();

      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop(); // close loading
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: AppTheme.accentGreen),
              SizedBox(width: 8),
              Text('连接与预检通过'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('系统发行版：${report.osName}'),
              Text('默认 Shell：${report.shellPath}'),
              Text('响应延迟：${report.latencyMs} ms'),
              Text('沙盒目录可写：${report.canWriteLabDir ? "是 (~/.termlab/labs)" : "否，请检查权限"}'),
              if (report.isRootUser) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.accentAmber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.accentAmber),
                  ),
                  child: const Text(
                    '提示：当前以 root 身份登录。建议为日常练习创建普通用户，TermLab 仍会开启高危命令拦截保护。',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('好的'),
            ),
          ],
        ),
      );
    } catch (e) {
      await transport.disconnect();
      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.accentRed,
          content: Text('连接失败：$e'),
        ),
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    ServerProfile server,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除服务器配置？'),
        content: Text('将删除「${server.name}」及其安全存储的本地密码/私钥，不会影响远程服务器本身。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentRed),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(serverRepositoryProvider).deleteServer(server);
      if (ref.read(activeServerIdProvider) == server.id) {
        ref.read(activeServerIdProvider.notifier).select(null);
      }
    }
  }
}

class _EmptyServerView extends StatelessWidget {
  const _EmptyServerView({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.dns_rounded, size: 64, color: AppTheme.accentCyan),
            const SizedBox(height: 16),
            Text(
              '还没有配置 Linux 服务器',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'TermLab 采用纯 SSH 直连架构，支持连接你的云服务器、树莓派或本地虚拟机。所有密码与私钥仅保存在本机安全区。',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, height: 1.5),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('添加第一台服务器'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServerCard extends StatelessWidget {
  const _ServerCard({
    required this.server,
    required this.isActive,
    required this.onSelect,
    required this.onTest,
    required this.onEdit,
    required this.onDelete,
  });

  final ServerProfile server;
  final bool isActive;
  final VoidCallback onSelect;
  final VoidCallback onTest;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isActive ? AppTheme.accentCyan : const Color(0xFF2D334A),
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onSelect,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.terminal_rounded,
                    color: isActive ? AppTheme.accentGreen : AppTheme.accentCyan,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                server.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isActive) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentGreen
                                      .withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  '当前选中',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.accentGreen,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${server.username}@${server.host}:${server.port}',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (server.detectedOs != null) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(
                      label: Text(server.detectedOs!, style: const TextStyle(fontSize: 11)),
                      visualDensity: VisualDensity.compact,
                    ),
                    if (server.detectedShell != null)
                      Chip(
                        label: Text(
                          server.detectedShell!,
                          style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: onTest,
                    icon: const Icon(Icons.network_check, size: 16),
                    label: const Text('测试与预检'),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: '编辑',
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: onEdit,
                  ),
                  IconButton(
                    tooltip: '删除',
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: AppTheme.accentRed,
                    ),
                    onPressed: onDelete,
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

class _ServerEditorSheet extends ConsumerStatefulWidget {
  const _ServerEditorSheet({this.existing});

  final ServerProfile? existing;

  @override
  ConsumerState<_ServerEditorSheet> createState() => _ServerEditorSheetState();
}

class _ServerEditorSheetState extends ConsumerState<_ServerEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _hostCtrl;
  late final TextEditingController _portCtrl;
  late final TextEditingController _userCtrl;
  final _passwordCtrl = TextEditingController();
  final _privateKeyCtrl = TextEditingController();
  final _passphraseCtrl = TextEditingController();

  late SshAuthMode _authMode;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _hostCtrl = TextEditingController(text: e?.host ?? '');
    _portCtrl = TextEditingController(text: (e?.port ?? 22).toString());
    _userCtrl = TextEditingController(text: e?.username ?? 'ubuntu');
    _authMode = e != null
        ? ServerRepository.authModeFromDb(e.authType)
        : SshAuthMode.password;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _hostCtrl.dispose();
    _portCtrl.dispose();
    _userCtrl.dispose();
    _passwordCtrl.dispose();
    _privateKeyCtrl.dispose();
    _passphraseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    widget.existing == null ? '添加 SSH 服务器' : '编辑 SSH 服务器',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: '备注名称',
                  hintText: '例如：我的阿里云 Ubuntu / 本地虚拟机',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? '请输入备注名称' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _hostCtrl,
                      decoration: const InputDecoration(
                        labelText: '主机地址 (IP / 域名)',
                        hintText: '192.168.1.10',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? '请输入主机地址' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _portCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: '端口'),
                      validator: (v) {
                        final p = int.tryParse(v ?? '');
                        if (p == null || p < 1 || p > 65535) return '无效端口';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _userCtrl,
                decoration: const InputDecoration(
                  labelText: '用户名（推荐使用普通非 root 用户）',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? '请输入用户名' : null,
              ),
              const SizedBox(height: 16),
              Text('认证方式', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              SegmentedButton<SshAuthMode>(
                segments: const [
                  ButtonSegment(
                    value: SshAuthMode.password,
                    label: Text('记住密码'),
                  ),
                  ButtonSegment(
                    value: SshAuthMode.passwordPrompt,
                    label: Text('每次输入'),
                  ),
                  ButtonSegment(
                    value: SshAuthMode.privateKey,
                    label: Text('SSH 私钥'),
                  ),
                ],
                selected: {_authMode},
                onSelectionChanged: (s) => setState(() => _authMode = s.first),
              ),
              const SizedBox(height: 12),
              if (_authMode == SshAuthMode.password)
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: widget.existing == null
                        ? 'SSH 密码（加密存入本机 Keychain/Keystore）'
                        : '留空则保持原密码不变',
                  ),
                  validator: (v) {
                    if (widget.existing == null && (v == null || v.isEmpty)) {
                      return '请输入密码';
                    }
                    return null;
                  },
                ),
              if (_authMode == SshAuthMode.privateKey) ...[
                TextFormField(
                  controller: _privateKeyCtrl,
                  maxLines: 4,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  decoration: InputDecoration(
                    labelText: widget.existing == null
                        ? '粘贴 OpenSSH / PEM 私钥全文'
                        : '粘贴新私钥（留空保持原有私钥）',
                    hintText: '-----BEGIN OPENSSH PRIVATE KEY-----\n...',
                  ),
                  validator: (v) {
                    if (widget.existing == null &&
                        (v == null || v.trim().isEmpty)) {
                      return '请粘贴 SSH 私钥内容';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _passphraseCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: '私钥口令 Passphrase（如无留空）',
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: Text(_saving ? '保存中...' : '保存服务器'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final id = await ref.read(serverRepositoryProvider).saveServer(
            existingId: widget.existing?.id,
            name: _nameCtrl.text,
            host: _hostCtrl.text,
            port: int.parse(_portCtrl.text.trim()),
            username: _userCtrl.text,
            authMode: _authMode,
            password: _passwordCtrl.text,
            privateKeyPem: _privateKeyCtrl.text,
            passphrase: _passphraseCtrl.text,
          );
      if (mounted) Navigator.of(context).pop(id);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
