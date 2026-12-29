import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:xterm/xterm.dart';

/// Custom mobile soft-keyboard bridge for [TerminalView] (`hardwareKeyboardOnly: true`).
///
/// Fixes `xterm` 4.0.0's `CustomTextEdit` limitation where `onAction` only
/// handles `TextInputAction.done` and drops `TextInputAction.newline` / `send` /
/// `go` / `next` emitted by Android IMEs (such as Xiaomi Security Keyboard,
/// Baidu IME, Sogou, and Gboard).
class MobileTerminalInput extends StatefulWidget {
  const MobileTerminalInput({
    super.key,
    required this.terminal,
    required this.child,
    this.focusNode,
    this.autofocus = true,
  });

  final Terminal terminal;
  final Widget child;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<MobileTerminalInput> createState() => _MobileTerminalInputState();
}

class _MobileTerminalInputState extends State<MobileTerminalInput>
    with TextInputClient {
  late FocusNode _focusNode;
  bool _ownsFocusNode = false;
  TextInputConnection? _connection;

  static const TextEditingValue _initState = TextEditingValue(
    text: '  ',
    selection: TextSelection.collapsed(offset: 2),
  );

  TextEditingValue _currentState = _initState;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode != null) {
      _focusNode = widget.focusNode!;
    } else {
      _focusNode = FocusNode();
      _ownsFocusNode = true;
    }
    _focusNode.addListener(_onFocusChange);
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _focusNode.requestFocus();
          _openConnection();
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant MobileTerminalInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      _focusNode.removeListener(_onFocusChange);
      if (_ownsFocusNode) {
        _focusNode.dispose();
        _ownsFocusNode = false;
      }
      if (widget.focusNode != null) {
        _focusNode = widget.focusNode!;
      } else {
        _focusNode = FocusNode();
        _ownsFocusNode = true;
      }
      _focusNode.addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _closeConnection();
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      _openConnection();
    } else {
      _closeConnection();
    }
  }

  void _openConnection() {
    if (_connection != null && _connection!.attached) {
      _connection!.show();
      return;
    }
    _currentState = _initState;
    _connection = TextInput.attach(
      this,
      const TextInputConfiguration(
        inputType: TextInputType.text,
        inputAction: TextInputAction.newline,
        keyboardAppearance: Brightness.dark,
        autocorrect: false,
        enableSuggestions: false,
        enableIMEPersonalizedLearning: false,
      ),
    );
    _connection!.setEditingState(_initState);
    _connection!.show();
  }

  void _closeConnection() {
    if (_connection != null && _connection!.attached) {
      _connection!.close();
    }
    _connection = null;
  }

  @override
  TextEditingValue? get currentTextEditingValue => _currentState;

  @override
  AutofillScope? get currentAutofillScope => null;

  @override
  void updateEditingValue(TextEditingValue value) {
    _currentState = value;

    // Wait until IME composition (e.g. Pinyin) finishes.
    if (!value.composing.isCollapsed) {
      return;
    }

    if (value.text.length < _initState.text.length) {
      final deletedCount = _initState.text.length - value.text.length;
      for (var i = 0; i < deletedCount; i++) {
        widget.terminal.keyInput(TerminalKey.backspace);
      }
    } else if (value.text.length > _initState.text.length) {
      final delta = value.text.substring(_initState.text.length);
      _dispatchText(delta);
    }

    if (value.text != _initState.text) {
      _currentState = _initState;
      _connection?.setEditingState(_initState);
    }
  }

  void _dispatchText(String delta) {
    if (delta.isEmpty) return;
    final normalized = delta.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    if (!normalized.contains('\n')) {
      widget.terminal.textInput(normalized);
      return;
    }
    final parts = normalized.split('\n');
    for (var i = 0; i < parts.length; i++) {
      if (parts[i].isNotEmpty) {
        widget.terminal.textInput(parts[i]);
      }
      if (i < parts.length - 1) {
        widget.terminal.keyInput(TerminalKey.enter);
      }
    }
  }

  @override
  void performAction(TextInputAction action) {
    switch (action) {
      case TextInputAction.newline:
      case TextInputAction.done:
      case TextInputAction.send:
      case TextInputAction.go:
      case TextInputAction.next:
      case TextInputAction.search:
      case TextInputAction.unspecified:
        widget.terminal.keyInput(TerminalKey.enter);
      default:
        break;
    }
  }

  @override
  void updateFloatingCursor(RawFloatingCursorPoint point) {}

  @override
  void showAutocorrectionPromptRect(int start, int end) {}

  @override
  void connectionClosed() {
    _connection = null;
  }

  @override
  void performPrivateCommand(String action, Map<String, dynamic> data) {}

  @override
  void insertContent(KeyboardInsertedContent content) {}

  @override
  void showToolbar() {}

  @override
  void didChangeInputControl(
    TextInputControl? oldControl,
    TextInputControl? newControl,
  ) {}

  @override
  void insertTextPlaceholder(Size size) {}

  @override
  void removeTextPlaceholder() {}

  @override
  void performSelector(String selectorName) {}

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        if (!_focusNode.hasFocus) {
          _focusNode.requestFocus();
        }
        _openConnection();
      },
      child: widget.child,
    );
  }
}
