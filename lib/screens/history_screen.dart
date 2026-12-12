import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../data/disease_knowledge_base.dart';
import '../models/crop_models.dart';
import '../services/app_state.dart';
import '../widgets/brand_header.dart';
import '../widgets/severity_badge.dart';
import 'result_screen.dart';

class HistoryScreen extends StatefulWidget {
  final AppState appState;

  const HistoryScreen({super.key, required this.appState});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'all'; // all | care | healthy

  Future<void> _handleSync() async {
    final result = await widget.appState.syncNow();
    if (!mounted) return;
    final isUrdu = widget.appState.isUrdu;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: result.reachedServer
            ? AppColors.primaryGreen
            : AppColors.harvestOrange,
        content: Text(isUrdu ? result.messageUr : result.messageEn),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.appState.isUrdu;
    final s = AppStrings(isUrdu: isUrdu);

    final filtered = widget.appState.history.where((record) {
      if (_filter == 'all') return true;
      if (!record.hasValidModelProvenance) {
        return false;
      }
      final d = DiseaseKnowledgeBase.tryGetById(record.diseaseId);
      if (d == null || d.crop != record.crop) return false;
      if (_filter == 'healthy') return d.severity == DiseaseSeverity.healthy;
      if (_filter == 'care') return d.severity != DiseaseSeverity.healthy;
      return true;
    }).toList();

    return Column(
      children: [
        BrandHeader(appState: widget.appState, titleOverride: s.historyTitle),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  children: [
                    _filterChip('all', s.filterAll),
                    _filterChip('care', s.filterNeedsAction),
                    _filterChip('healthy', s.filterHealthy),
                  ],
                ),
              ),
              if (widget.appState.pendingSyncCount > 0)
                ElevatedButton.icon(
                  onPressed: widget.appState.isSyncing ? null : _handleSync,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.harvestOrange,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                  ),
                  icon: widget.appState.isSyncing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.sync_rounded, size: 18),
                  label: Text(
                    '${widget.appState.pendingSyncCount}',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      s.noScansYet,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final record = filtered[index];
                    final advisory = record.hasValidModelProvenance
                        ? DiseaseKnowledgeBase.tryGetById(record.diseaseId)
                        : null;
                    final disease =
                        advisory?.crop == record.crop ? advisory : null;
                    final dateStr =
                        DateFormat('dd MMM, hh:mm a').format(record.timestamp);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(14),
                        leading: CircleAvatar(
                          backgroundColor: disease?.severity.softBackground ??
                              AppColors.softYellow,
                          child: Icon(
                            disease?.severity.icon ??
                                Icons.info_outline_rounded,
                            color:
                                disease?.severity.color ?? AppColors.darkAmber,
                          ),
                        ),
                        title: Text(
                          disease?.name(isUrdu: isUrdu) ??
                              s.unverifiedHistoryTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),
                            if (disease == null)
                              Text(
                                s.unverifiedHistoryMessage,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              )
                            else ...[
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  SeverityBadge(
                                    severity: disease.severity,
                                    isUrdu: isUrdu,
                                  ),
                                  Text(
                                    '${record.crop!.label(isUrdu: isUrdu)} • ${(record.confidence * 100).toStringAsFixed(0)}%',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    record.synced
                                        ? Icons.cloud_done_rounded
                                        : Icons.cloud_off_rounded,
                                    size: 14,
                                    color: record.synced
                                        ? AppColors.primaryGreen
                                        : AppColors.darkAmber,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    '${record.synced ? s.syncedLabel : s.pendingSyncLabel} • $dateStr',
                                    style: const TextStyle(fontSize: 11.5),
                                  ),
                                ],
                              ),
                            ],
                            if (disease == null) ...[
                              const SizedBox(height: 6),
                              Text(dateStr,
                                  style: const TextStyle(fontSize: 11.5)),
                            ],
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ResultScreen(
                                appState: widget.appState,
                                record: record,
                                inferenceMs: 35,
                                engineMode: 'Saved Record',
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _filterChip(String id, String label) {
    final active = _filter == id;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      selectedColor: AppColors.softMint,
      labelStyle: TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: 12,
        color: active ? AppColors.deepForest : AppColors.textSecondary,
      ),
      onSelected: (_) => setState(() => _filter = id),
    );
  }
}
