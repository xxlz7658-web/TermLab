import 'package:material_ui/material_ui.dart';
import 'package:termlab/app/theme/app_theme.dart';

/// Mobile Linux shortcut bar displayed above the soft keyboard in the terminal
/// workspace, solving mobile input friction for Tab, Ctrl, Esc, arrows, and
/// shell operators.
class LinuxAccessoryKeyboard extends StatelessWidget {
  const LinuxAccessoryKeyboard({
    super.key,
    required this.ctrlActive,
    required this.onToggleCtrl,
    required this.onSendSequence,
  });

  final bool ctrlActive;
  final VoidCallback onToggleCtrl;
  final ValueChanged<String> onSendSequence;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: const BoxDecoration(
        color: Color(0xFF1A1B26),
        border: Border(
          top: BorderSide(color: Color(0xFF2D334A)),
          bottom: BorderSide(color: Color(0xFF2D334A)),
        ),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        children: [
          _KeyChip(label: '↵', accent: AppTheme.accentGreen, onTap: () => onSendSequence('\r')),
          _KeyChip(label: 'Tab', onTap: () => onSendSequence('\t')),
          _KeyChip(
            label: 'Ctrl',
            isHighlighted: ctrlActive,
            onTap: onToggleCtrl,
          ),
          _KeyChip(label: 'Esc', onTap: () => onSendSequence('\x1b')),
          _KeyChip(label: 'Ctrl+C', accent: AppTheme.accentRed, onTap: () => onSendSequence('\x03')),
          _KeyChip(label: 'Ctrl+L', onTap: () => onSendSequence('\x0c')),
          _KeyChip(label: '↑', onTap: () => onSendSequence('\x1b[A')),
          _KeyChip(label: '↓', onTap: () => onSendSequence('\x1b[B')),
          _KeyChip(label: '←', onTap: () => onSendSequence('\x1b[D')),
          _KeyChip(label: '→', onTap: () => onSendSequence('\x1b[C')),
          _KeyChip(label: '/', onTap: () => onSendSequence('/')),
          _KeyChip(label: '-', onTap: () => onSendSequence('-')),
          _KeyChip(label: '|', onTap: () => onSendSequence('|')),
          _KeyChip(label: '>', onTap: () => onSendSequence('>')),
          _KeyChip(label: '~', onTap: () => onSendSequence('~')),
          _KeyChip(label: '*', onTap: () => onSendSequence('*')),
          _KeyChip(label: '.', onTap: () => onSendSequence('.')),
        ],
      ),
    );
  }
}

class _KeyChip extends StatelessWidget {
  const _KeyChip({
    required this.label,
    required this.onTap,
    this.isHighlighted = false,
    this.accent,
  });

  final String label;
  final VoidCallback onTap;
  final bool isHighlighted;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final bg = isHighlighted
        ? AppTheme.accentCyan
        : const Color(0xFF282D42);
    final fg = isHighlighted
        ? const Color(0xFF13151F)
        : (accent ?? const Color(0xFFC0CAF5));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          borderRadius: BorderRadius.circular(7),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 38),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
