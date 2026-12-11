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
    final farmerName = appState.farmer?.name ?? (isUrdu ? 'کسان دوست' : 'Farmer');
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
                      isUrdu ? 'سلام، $farmerName!' : 'Assalam-o-Alaikum, $farmerName!',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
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

              // Prominent Green -> Orange Hero Scan CTA
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.primaryGreen,
                      AppColors.harvestOrange,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.harvestOrange.withValues(alpha: 0.25),
                      blurRadius: 16,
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
                            color: AppColors.sunYellow,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            isUrdu ? 'تیز آف لائن تشخیص' : 'INSTANT OFFLINE AI',
                            style: const TextStyle(
                              color: AppColors.deepForest,
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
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
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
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
                          backgroundColor: AppColors.sunYellow,
                          foregroundColor: AppColors.deepForest,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.camera_alt_rounded, size: 22),
                        label: Text(
                          s.scanNowBtn,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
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

              // 4 Major Pakistani Crops Selector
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
                  final disease =
                      DiseaseKnowledgeBase.getById(record.diseaseId);
                  final pct = (record.confidence * 100).toStringAsFixed(0);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: disease.severity.softBackground,
                        child: Icon(
                          disease.severity.icon,
                          color: disease.severity.color,
                        ),
                      ),
                      title: Text(
                        disease.name(isUrdu: isUrdu),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            SeverityBadge(
                              severity: disease.severity,
                              isUrdu: isUrdu,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$pct%',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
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
