import 'package:material_ui/material_ui.dart';
import 'package:xterm/xterm.dart';

class AppTheme {
  AppTheme._();

  static const Color terminalBg = Color(0xFF1A1B26);
  static const Color terminalSurface = Color(0xFF24283B);
  static const Color accentCyan = Color(0xFF7AA2F7);
  static const Color accentGreen = Color(0xFF9ECE6A);
  static const Color accentAmber = Color(0xFFE0AF68);
  static const Color accentRed = Color(0xFFF7768E);

  static ThemeData darkTheme() {
    const scheme = ColorScheme.dark(
      primary: accentCyan,
      secondary: accentGreen,
      tertiary: accentAmber,
      error: accentRed,
      surface: Color(0xFF161822),
      surfaceContainerHighest: Color(0xFF24283B),
      onSurface: Color(0xFFC0CAF5),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF13151F),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1A1B26),
        foregroundColor: Color(0xFFC0CAF5),
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF1E2130),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFF2D334A)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1E2130),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF2D334A)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF2D334A)),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Color(0xFF1A1B26),
        indicatorColor: Color(0xFF2A314A),
      ),
    );
  }

  /// Tokyo Night palette for the embedded xterm terminal view.
  static const TerminalTheme tokyoNightTerminalTheme = TerminalTheme(
    cursor: Color(0xFFC0CAF5),
    selection: Color(0x5533467C),
    foreground: Color(0xFFC0CAF5),
    background: terminalBg,
    black: Color(0xFF15161E),
    red: Color(0xFFF7768E),
    green: Color(0xFF9ECE6A),
    yellow: Color(0xFFE0AF68),
    blue: Color(0xFF7AA2F7),
    magenta: Color(0xFFBB9AF7),
    cyan: Color(0xFF7DCFFF),
    white: Color(0xFFA9B1D6),
    brightBlack: Color(0xFF414868),
    brightRed: Color(0xFFF7768E),
    brightGreen: Color(0xFF9ECE6A),
    brightYellow: Color(0xFFE0AF68),
    brightBlue: Color(0xFF7AA2F7),
    brightMagenta: Color(0xFFBB9AF7),
    brightCyan: Color(0xFF7DCFFF),
    brightWhite: Color(0xFFC0CAF5),
    searchHitBackground: Color(0xFFE0AF68),
    searchHitBackgroundCurrent: Color(0xFFFF9E64),
    searchHitForeground: Color(0xFF1A1B26),
  );
}
