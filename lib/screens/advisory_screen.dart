import 'package:material_ui/material_ui.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../models/crop_models.dart';
import '../services/app_state.dart';
import '../widgets/severity_badge.dart';

class AdvisoryScreen extends StatelessWidget {
  final AppState appState;
  final DiseaseAdvisory advisory;

  const AdvisoryScreen({
    super.key,
    required this.appState,
    required this.advisory,
  });

  @override
  Widget build(BuildContext context) {
    final isUrdu = appState.isUrdu;
    final s = AppStrings(isUrdu: isUrdu);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.advisoryTitle),
        actions: [
          IconButton(
            tooltip: s.switchLanguage,
            onPressed: appState.toggleLanguage,
            icon: const Icon(Icons.translate_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  advisory.severity.softBackground,
                  Colors.white,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: advisory.severity.color.withValues(alpha: 0.55),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SeverityBadge(
                      severity: advisory.severity,
                      isUrdu: isUrdu,
                      large: true,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.softMint,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.primaryGreen),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.verified_user_rounded,
                              size: 16, color: AppColors.primaryGreen),
                          const SizedBox(width: 5),
                          Text(
                            s.expertVerified,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.deepForest,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  advisory.name(isUrdu: isUrdu),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${advisory.crop.bilingualLabel()} • ${advisory.name(isUrdu: !isUrdu)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  advisory.description(isUrdu: isUrdu),
                  style: const TextStyle(fontSize: 14, height: 1.55),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Symptoms (Yellow Card)
          _bulletSection(
            title: s.symptomsHeading,
            items: advisory.symptoms(isUrdu: isUrdu),
            icon: Icons.visibility_rounded,
            accent: AppColors.amberGold,
            bg: AppColors.softYellow,
            titleColor: AppColors.darkAmber,
          ),
          const SizedBox(height: 12),

          // Causes (Orange Card)
          _bulletSection(
            title: s.causesHeading,
            items: advisory.causes(isUrdu: isUrdu),
            icon: Icons.help_outline_rounded,
            accent: AppColors.harvestOrange,
            bg: AppColors.softOrange,
            titleColor: AppColors.deepOrange,
          ),
          const SizedBox(height: 12),

          // Management (Green Card)
          _bulletSection(
            title: s.managementHeading,
            items: advisory.management(isUrdu: isUrdu),
            icon: Icons.healing_rounded,
            accent: AppColors.primaryGreen,
            bg: AppColors.softMint,
            titleColor: AppColors.deepForest,
          ),
          const SizedBox(height: 12),

          // Prevention (White Card with Green Border)
          _bulletSection(
            title: s.preventionHeading,
            items: advisory.prevention(isUrdu: isUrdu),
            icon: Icons.shield_rounded,
            accent: AppColors.vibrantLeaf,
            bg: Colors.white,
            titleColor: AppColors.deepForest,
          ),
          const SizedBox(height: 12),

          // Verified Pesticide Guidance (Orange-bordered white card)
          _textSection(
            title: s.pesticideHeading,
            body: advisory.pesticideGuidance(isUrdu: isUrdu),
            icon: Icons.science_rounded,
            accent: AppColors.harvestOrange,
            bg: AppColors.softOrange.withValues(alpha: 0.5),
            titleColor: AppColors.deepOrange,
          ),
          const SizedBox(height: 12),

          // Critical Safety Precautions (Red Alert Card)
          _textSection(
            title: s.safetyHeading,
            body: advisory.safetyPrecautions(isUrdu: isUrdu),
            icon: Icons.health_and_safety_rounded,
            accent: AppColors.alertRed,
            bg: AppColors.softRed,
            titleColor: AppColors.deepRed,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _bulletSection({
    required String title,
    required List<String> items,
    required IconData icon,
    required Color accent,
    required Color bg,
    required Color titleColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: titleColor, size: 21),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15.5,
                    color: titleColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Icon(Icons.circle, size: 7, color: titleColor),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 13.8,
                        height: 1.5,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _textSection({
    required String title,
    required String body,
    required IconData icon,
    required Color accent,
    required Color bg,
    required Color titleColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: titleColor, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15.5,
                    color: titleColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              fontSize: 13.8,
              height: 1.55,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
