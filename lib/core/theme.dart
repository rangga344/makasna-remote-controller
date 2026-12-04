import 'package:flutter/material.dart';

/// Colour + ThemeData tokens. All raw colours live here; screens must use
/// [MakasnaTheme] or the tokens in `design_system.dart`, never a literal
/// `Color(0xFF…)` inline.
class MakasnaTheme {
  static const Color background = Color(0xFF08080A);
  static const Color panel = Color(0xFF121217);
  static const Color panelElevated = Color(0xFF18181F);
  static const Color panelInput = Color(0xFF0E0E12);
  static const Color panelCode = Color(0xFF0C1019);
  static const Color border = Color(0xFF27272A);
  static const Color borderFocus = Color(0xFF3F3F46);

  static const Color cyan = Color(0xFF00E5FF);
  static const Color cyanDim = Color(0x2600E5FF);
  static const Color blue = Color(0xFF2563EB);
  static const Color blueLight = Color(0xFF60A5FA);
  static const Color blueDim = Color(0x263B82F6);
  static const Color green = Color(0xFF10B981);
  static const Color greenDim = Color(0x2610B981);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberDim = Color(0x26F59E0B);
  static const Color red = Color(0xFFEF4444);
  static const Color redDim = Color(0x26EF4444);
  static const Color redGlow = Color(0x66EF4444);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA1A1AA);
  static const Color textDim = Color(0xFF71717A);

  static ThemeData get themeData {
    const textTheme = TextTheme(
      displaySmall: TextStyle(
          color: textPrimary, fontSize: 20, fontWeight: FontWeight.w800),
      titleLarge: TextStyle(
          color: textPrimary, fontSize: 16, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(
          color: textPrimary, fontSize: 14, fontWeight: FontWeight.w700),
      bodyLarge: TextStyle(
          color: textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          height: 1.45),
      bodyMedium: TextStyle(
          color: textSecondary,
          fontSize: 12.5,
          fontWeight: FontWeight.w400,
          height: 1.45),
      bodySmall: TextStyle(
          color: textSecondary,
          fontSize: 11.5,
          fontWeight: FontWeight.w400,
          height: 1.4),
      labelLarge: TextStyle(
          color: textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6),
      labelMedium: TextStyle(
          color: cyan,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6),
    );

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: cyan,
      textTheme: textTheme,
      colorScheme: const ColorScheme.dark(
        primary: cyan,
        onPrimary: Colors.black,
        secondary: blue,
        surface: panel,
        onSurface: textPrimary,
        error: red,
        onError: Colors.white,
      ),
      dividerColor: border,
      appBarTheme: const AppBarTheme(
        backgroundColor: panel,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
        iconTheme: IconThemeData(color: cyan),
        actionsIconTheme: IconThemeData(color: cyan),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: panel,
        selectedItemColor: cyan,
        unselectedItemColor: textDim,
        selectedLabelStyle:
            TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        unselectedLabelStyle:
            TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      tabBarTheme: const TabBarTheme(
        indicatorColor: cyan,
        labelColor: cyan,
        unselectedLabelColor: textDim,
        labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        unselectedLabelStyle:
            TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      cardTheme: CardTheme(
        color: panel,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: border, width: 1),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: panelElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: border),
        ),
        titleTextStyle: const TextStyle(
            color: textPrimary, fontSize: 16, fontWeight: FontWeight.w700),
        contentTextStyle:
            const TextStyle(color: textSecondary, fontSize: 13, height: 1.45),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: panelElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: border),
        ),
        textStyle: const TextStyle(color: textPrimary, fontSize: 13),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: panelElevated,
        contentTextStyle: const TextStyle(
            color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: panelInput,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: cyan, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: red, width: 1.5),
        ),
        labelStyle: const TextStyle(color: textSecondary, fontSize: 13),
        hintStyle: const TextStyle(color: textDim, fontSize: 13),
        errorStyle: const TextStyle(color: red, fontSize: 11.5),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cyan,
          foregroundColor: Colors.black,
          disabledBackgroundColor: border,
          disabledForegroundColor: textDim,
          textStyle: const TextStyle(
              fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.6),
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cyan,
          side: const BorderSide(color: cyan),
          textStyle: const TextStyle(
              fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.6),
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: cyan,
          minimumSize: const Size(44, 44),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(44, 44),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? Colors.black : textDim,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? cyan : border,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? cyan : null,
        ),
        checkColor: WidgetStateProperty.all(Colors.black),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        side: const BorderSide(color: borderFocus),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: cyan,
        inactiveTrackColor: border,
        thumbColor: cyan,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: cyan),
      dividerTheme: const DividerThemeData(color: border, thickness: 1),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        titleTextStyle: TextStyle(
            color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
        subtitleTextStyle: TextStyle(color: textDim, fontSize: 11.5),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: panelElevated,
        labelStyle: const TextStyle(color: textPrimary, fontSize: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
          side: const BorderSide(color: border),
        ),
      ),
    );
  }
}
