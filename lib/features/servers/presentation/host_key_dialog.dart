import 'package:material_ui/material_ui.dart';
import 'package:termlab/app/theme/app_theme.dart';
import 'package:termlab/core/ssh/ssh_transport.dart';

/// Displays a TOFU confirmation dialog on first contact, or a prominent red
/// MITM warning when the server's SSH host key fingerprint has changed.
Future<bool> showHostKeyVerificationDialog(
  BuildContext context,
  HostKeyVerificationRequest request,
) async {
  final isMismatch = request.status == HostKeyCheckStatus.mismatch;

  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return AlertDialog(
        title: Row(
          children: [
            Icon(
              isMismatch ? Icons.gpp_bad_rounded : Icons.verified_user_outlined,
              color: isMismatch ? AppTheme.accentRed : AppTheme.accentAmber,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isMismatch ? '警告：主机指纹已变更' : '首次连接：确认主机指纹',
                style: const TextStyle(fontSize: 17),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isMismatch
                    ? '服务器 ${request.hostPort} 返回的主机密钥与之前信任的记录不一致！这可能是服务器重装系统导致的，也可能是中间人攻击（MITM）。'
                    : '首次连接到 ${request.hostPort}。请核对以下 SSH 主机公钥指纹，确认无误后点击信任。',
              ),
              const SizedBox(height: 12),
              _FingerprintBox(
                label: '算法类型',
                value: request.keyType,
              ),
              const SizedBox(height: 8),
              _FingerprintBox(
                label: isMismatch ? '当前服务端指纹' : 'SHA256 指纹',
                value: request.fingerprintSha256,
                highlightColor: isMismatch ? AppTheme.accentRed : AppTheme.accentCyan,
              ),
              if (isMismatch && request.previousFingerprintSha256 != null) ...[
                const SizedBox(height: 8),
                _FingerprintBox(
                  label: '本地历史指纹',
                  value: request.previousFingerprintSha256!,
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('拒绝连接'),
          ),
          FilledButton(
            style: isMismatch
                ? FilledButton.styleFrom(backgroundColor: AppTheme.accentRed)
                : null,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(isMismatch ? '清除旧指纹并信任' : '信任并继续'),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

class _FingerprintBox extends StatelessWidget {
  const _FingerprintBox({
    required this.label,
    required this.value,
    this.highlightColor,
  });

  final String label;
  final String value;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.terminalBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (highlightColor ?? const Color(0xFF2D334A)).withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white60,
                ),
          ),
          const SizedBox(height: 4),
          SelectableText(
            value,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              color: highlightColor ?? Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Prompts the learner for a one-time SSH password when authMode is `passwordPrompt`.
Future<String?> showPasswordPromptDialog(
  BuildContext context, {
  required String serverLabel,
  required String username,
}) async {
  final controller = TextEditingController();
  final result = await showDialog<String?>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: Text('输入 SSH 密码 ($username)'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('服务器：$serverLabel（本次密码仅用于当前会话，不会落盘保存）'),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            obscureText: true,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: '密码',
              prefixIcon: Icon(Icons.lock_outline),
            ),
            onSubmitted: (val) => Navigator.of(ctx).pop(val),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(null),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(controller.text),
          child: const Text('连接'),
        ),
      ],
    ),
  );
  controller.dispose();
  return result;
}
