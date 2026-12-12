import 'package:material_ui/material_ui.dart';

/// Agricultural technology color system for FasalShifa.
/// High-contrast outdoor daylight palette supporting English LTR and Urdu RTL.
class AppColors {
  AppColors._();

  // Primary Agricultural Greens
  static const Color deepGreen = Color(0xFF173F35);
  static const Color deepForest = deepGreen;
  static const Color primaryGreen = Color(0xFF2E7058);
  static const Color freshGreen = Color(0xFF4A9672);
  static const Color vibrantLeaf = freshGreen;
  static const Color softGreen = Color(0xFFE7F2EA);
  static const Color softMint = softGreen;

  // Oranges (Action CTAs, Scan Triggers, Moderate Risk)
  static const Color vibrantOrange = Color(0xFFD8893E);
  static const Color harvestOrange = vibrantOrange;
  static const Color warmOrange = Color(0xFFE6A15B);
  static const Color deepOrange = Color(0xFFAD602A);
  static const Color softOrange = Color(0xFFFAF0E5);

  // Yellows (Streaks, Highlights, Early Caution)
  static const Color goldenYellow = Color(0xFFE8B957);
  static const Color sunYellow = goldenYellow;
  static const Color amberGold = Color(0xFFC99237);
  static const Color darkAmber = Color(0xFF79541F);
  static const Color softYellow = Color(0xFFFBF4E4);

  // Alert Reds (Severe Disease, Critical Safety Warnings)
  static const Color alertRed = Color(0xFFC84E48);
  static const Color deepRed = Color(0xFF963A36);
  static const Color softRed = Color(0xFFF8E9E7);

  // Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF5F7F4);
  static const Color background = offWhite;
  static const Color cardSurface = white;
  static const Color textPrimary = Color(0xFF1E2B25);
  static const Color textSecondary = Color(0xFF64736A);
  static const Color borderLight = Color(0xFFE2E8E3);
}
