import 'package:material_ui/material_ui.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../data/disease_knowledge_base.dart';
import '../models/crop_models.dart';
import '../services/app_state.dart';
import '../widgets/brand_header.dart';
import '../widgets/crop_selector_grid.dart';
import '../widgets/engagement_streak_card.dart';
import '../widgets/severity_badge.dart';
import 'result_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppState appState;
  final void Function(CropType? preselectedCrop) onOpenScan;
  final VoidCallback onOpenHistory;

  const HomeScreen({
    super.key,
    required this.appState,
    required this.onOpenScan,
    required this.onOpenHistory,
  });

  @override
  Widget build(BuildContext context) {
    final isUrdu = appState.isUrdu;
    final s = AppStrings(isUrdu: isUrdu);
    final farmerName =
        appState.farmer?.name ?? (isUrdu ? 'کسان دوست' : 'Farmer');
    final recent = appState.history.take(3).toList();

    return Column(
      children: [
        BrandHeader(appState: appState),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              // Greeting + Pending Sync Pill
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isUrdu
                          ? 'سلام، $farmerName!'
                          : 'Assalam-o-Alaikum, $farmerName!',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (appState.pendingSyncCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.softYellow,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.amberGold),
                      ),
                      child: Text(
                        isUrdu
                            ? '${appState.pendingSyncCount} سنک باقی'
                            : '${appState.pendingSyncCount} Pending',
                        style: const TextStyle(
                          color: AppColors.darkAmber,
                          fontWeight: FontWeight.w800,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              // Primary scan action
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.deepGreen,
                      AppColors.primaryGreen,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.deepGreen.withValues(alpha: 0.14),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Text(
                            isUrdu
                                ? 'آف لائن فصل معلومات'
                                : 'OFFLINE CROP GUIDES',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 10.5,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      s.scanHeroTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.scanHeroSubtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.94),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => onOpenScan(null),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.deepForest,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.camera_alt_rounded, size: 22),
                        label: Text(
                          s.scanNowBtn,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Daily Engagement & Farming Streak Card (Yellow/Orange/Green)
              EngagementStreakCard(appState: appState),
              const SizedBox(height: 18),

              // Supported crop advisory catalogs
              Text(
                s.selectCropTitle,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              CropSelectorGrid(
                selectedCrop: null,
                isUrdu: isUrdu,
                onSelect: (crop) => onOpenScan(crop),
              ),
              const SizedBox(height: 20),

              // Recent Scans
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    s.recentScansTitle,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (appState.history.isNotEmpty)
                    TextButton(
                      onPressed: onOpenHistory,
                      child: Text(s.viewAll),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (recent.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.softMint,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.primaryGreen.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.eco_rounded,
                          color: AppColors.primaryGreen, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          s.noScansYet,
                          style: const TextStyle(
                            color: AppColors.deepForest,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...recent.map((record) {
                  final advisory = record.hasValidModelProvenance
                      ? DiseaseKnowledgeBase.tryGetById(record.diseaseId)
                      : null;
                  final disease =
                      advisory?.crop == record.crop ? advisory : null;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: disease?.severity.softBackground ??
                            AppColors.softYellow,
                        child: Icon(
                          disease?.severity.icon ?? Icons.info_outline_rounded,
                          color: disease?.severity.color ?? AppColors.darkAmber,
                        ),
                      ),
                      title: Text(
                        disease?.name(isUrdu: isUrdu) ??
                            s.unverifiedHistoryTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: disease == null
                            ? Text(
                                s.unverifiedHistoryMessage,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              )
                            : SeverityBadge(
                                severity: disease.severity,
                                isUrdu: isUrdu,
                              ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ResultScreen(
                              appState: appState,
                              record: record,
                              inferenceMs: 42,
                              engineMode: 'Offline History',
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}
