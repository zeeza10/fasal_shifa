import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static const String urduFontFamily = 'NotoNastaliqUrdu';

  static TextStyle textStyle({
    required bool isUrdu,
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w500,
    Color color = AppColors.textPrimary,
    double? height,
  }) {
    return TextStyle(
      fontFamily: isUrdu ? urduFontFamily : null,
      fontFamilyFallback: const [urduFontFamily],
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height ?? (isUrdu ? 1.85 : 1.38),
    );
  }

  static ThemeData buildTheme({required bool isUrdu}) {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: isUrdu ? urduFontFamily : null,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.deepGreen,
        primary: AppColors.deepGreen,
        secondary: AppColors.vibrantOrange,
        tertiary: AppColors.goldenYellow,
        error: AppColors.alertRed,
        surface: AppColors.white,
      ),
      scaffoldBackgroundColor: AppColors.offWhite,
    );

    final lineHeight = isUrdu ? 1.8 : 1.35;
    final textTheme = base.textTheme
        .apply(
          fontFamily: isUrdu ? urduFontFamily : null,
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        )
        .copyWith(
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            height: lineHeight,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            height: lineHeight,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            height: lineHeight,
          ),
          bodyLarge: base.textTheme.bodyLarge?.copyWith(height: lineHeight),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(height: lineHeight),
          bodySmall: base.textTheme.bodySmall?.copyWith(height: lineHeight),
        );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.deepGreen,
        foregroundColor: AppColors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: isUrdu ? urduFontFamily : null,
          color: AppColors.white,
          fontSize: isUrdu ? 18 : 19,
          fontWeight: FontWeight.w800,
          height: isUrdu ? 1.7 : 1.25,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 2,
        shadowColor: AppColors.deepGreen.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borderLight, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.deepGreen,
          foregroundColor: AppColors.white,
          elevation: 0,
          padding: EdgeInsets.symmetric(
            horizontal: 20,
            vertical: isUrdu ? 12 : 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontFamily: isUrdu ? urduFontFamily : null,
            fontWeight: FontWeight.w700,
            fontSize: isUrdu ? 15 : 15,
            height: isUrdu ? 1.65 : 1.25,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.deepGreen,
          side: const BorderSide(color: AppColors.borderLight, width: 1.3),
          padding: EdgeInsets.symmetric(
            horizontal: 18,
            vertical: isUrdu ? 12 : 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontFamily: isUrdu ? urduFontFamily : null,
            fontWeight: FontWeight.w700,
            fontSize: isUrdu ? 14 : 14,
            height: isUrdu ? 1.65 : 1.25,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.deepGreen, width: 2),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
