import 'package:material_ui/material_ui.dart';

/// Agricultural technology color system for FasalShifa.
/// High-contrast outdoor daylight palette supporting English LTR and Urdu RTL.
class AppColors {
  AppColors._();

  // Primary Agricultural Greens
  static const Color deepGreen = Color(0xFF14532D);
  static const Color deepForest = deepGreen;
  static const Color primaryGreen = Color(0xFF15803D);
  static const Color freshGreen = Color(0xFF22C55E);
  static const Color vibrantLeaf = freshGreen;
  static const Color softGreen = Color(0xFFDCFCE7);
  static const Color softMint = softGreen;

  // Oranges (Action CTAs, Scan Triggers, Moderate Risk)
  static const Color vibrantOrange = Color(0xFFF97316);
  static const Color harvestOrange = vibrantOrange;
  static const Color warmOrange = Color(0xFFFB923C);
  static const Color deepOrange = Color(0xFFEA580C);
  static const Color softOrange = Color(0xFFFFF2E5);

  // Yellows (Streaks, Highlights, Early Caution)
  static const Color goldenYellow = Color(0xFFFACC15);
  static const Color sunYellow = goldenYellow;
  static const Color amberGold = Color(0xFFEAB308);
  static const Color darkAmber = Color(0xFF92400E);
  static const Color softYellow = Color(0xFFFEF9C3);

  // Alert Reds (Severe Disease, Critical Safety Warnings)
  static const Color alertRed = Color(0xFFDC2626);
  static const Color deepRed = Color(0xFF991B1B);
  static const Color softRed = Color(0xFFFEE2E2);

  // Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF8FAF5);
  static const Color background = offWhite;
  static const Color cardSurface = white;
  static const Color textPrimary = Color(0xFF142419);
  static const Color textSecondary = Color(0xFF4B5E51);
  static const Color borderLight = Color(0xFFE2E8E4);
}
