import 'package:flutter/material.dart';

/// 页面配色，尽量贴近截图
const Color labelGray = Color(0xFF9A9A9A);
const Color valueBlack = Color(0xFF333333);
const Color titleBlack = Color(0xFF1F1F1F);
const Color hairLineGray = Color(0xFFF0F0F0);
const Color bandGray = Color(0xFFF5F6F7);
const Color accentRed = Color(0xFFE4393C);
const Color accentGreen = Color(0xFF2BB673);
const Color linkTeal = Color(0xFF3FBFBF);
const Color countBlue = Color(0xFF2196F3);
const Color chipGray = Color(0xFFA6A6A6);

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: accentRed,
      onPrimary: Colors.white,
      secondary: linkTeal,
      background: Colors.white,
      onBackground: valueBlack,
      surface: Colors.white,
      onSurface: valueBlack,
    ),
    scaffoldBackgroundColor: Colors.white,
    splashFactory: InkRipple.splashFactory,
    dividerColor: hairLineGray,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: accentRed,
      selectionColor: Color(0x33E4393C),
    ),
  );
}
