import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const primary = Color(0xFF635BFF);
  static const primaryDark = Color(0xFF5148E5);
  static const primaryLight = Color(0xFFEAE9FF);
  static const secondary = Color(0xFF20B8A5);

  static const background = Color(0xFFF8F9FC);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSecondary = Color(0xFFF1F2F7);
  static const textPrimary = Color(0xFF191A23);
  static const textSecondary = Color(0xFF737586);
  static const border = Color(0xFFE7E8EF);

  static const darkBackground = Color(0xFF11121A);
  static const darkSurface = Color(0xFF1B1C27);
  static const darkSurfaceSecondary = Color(0xFF252634);
  static const darkTextPrimary = Color(0xFFF5F5FA);
  static const darkTextSecondary = Color(0xFFA3A5B5);
  static const darkBorder = Color(0xFF303140);

  static const success = Color(0xFF20A779);
  static const warning = Color(0xFFE5A13A);
  static const error = Color(0xFFDC5555);
  static const info = Color(0xFF4285E8);
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const section = 32.0;
}

abstract final class AppRadius {
  static const small = 8.0;
  static const medium = 12.0;
  static const large = 16.0;
  static const extraLarge = 20.0;
  static const full = 999.0;
}
