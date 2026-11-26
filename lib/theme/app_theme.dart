import 'package:material_ui/material_ui.dart';

/// Brand colours: syrup brown, golden waffle, berry red and cream.
class AppColors {
  AppColors._();

  static const syrupBrown = Color(0xFF5D3A1A);
  static const waffleGold = Color(0xFFE0A43A);
  static const berryRed = Color(0xFFB23A48);
  static const cream = Color(0xFFFFF8EC);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.waffleGold,
      primary: AppColors.syrupBrown,
      secondary: AppColors.berryRed,
      surface: AppColors.cream,
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.cream,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.syrupBrown,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.berryRed,
        foregroundColor: Colors.white,
      ),
    );
  }
}
