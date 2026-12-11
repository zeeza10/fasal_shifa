import 'package:material_ui/material_ui.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../data/disease_knowledge_base.dart';
import '../models/crop_models.dart';
import '../services/app_state.dart';

class EngagementStreakCard extends StatelessWidget {
  final AppState appState;

  const EngagementStreakCard({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final isUrdu = appState.isUrdu;
    final s = AppStrings(isUrdu: isUrdu);
    final tipIndex = DateTime.now().day % DiseaseKnowledgeBase.dailyTips.length;
    final tip = DiseaseKnowledgeBase.dailyTips[tipIndex];
    final checkedIn = appState.checkedInToday;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.softYellow, AppColors.softOrange],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.amberGold.withValues(alpha: 0.65),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.harvestOrange,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: AppColors.sunYellow,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isUrdu
                          ? '${appState.streakDays} دن کا تسلسل'
                          : '${appState.streakDays}-Day Streak',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.dailyStreakTitle,
                  style: const TextStyle(
                    color: AppColors.darkAmber,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  tip.crop.icon,
                  color: AppColors.primaryGreen,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isUrdu ? tip.titleUr : tip.titleEn,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isUrdu ? tip.bodyUr : tip.bodyEn,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: checkedIn ? null : appState.completeDailyCheckIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: checkedIn
                    ? AppColors.primaryGreen
                    : AppColors.harvestOrange,
                disabledBackgroundColor: AppColors.primaryGreen,
                disabledForegroundColor: Colors.white,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: Icon(
                checkedIn ? Icons.check_circle_rounded : Icons.task_alt_rounded,
                size: 20,
              ),
              label: Text(
                checkedIn ? s.dailyCheckInDone : s.dailyCheckInBtn,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
