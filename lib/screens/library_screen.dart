import 'package:material_ui/material_ui.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../data/disease_knowledge_base.dart';
import '../models/crop_models.dart';
import '../services/app_state.dart';
import '../widgets/brand_header.dart';
import '../widgets/severity_badge.dart';
import 'advisory_screen.dart';

class LibraryScreen extends StatefulWidget {
  final AppState appState;

  const LibraryScreen({super.key, required this.appState});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  CropType? _selectedCrop;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.appState.isUrdu;
    final s = AppStrings(isUrdu: isUrdu);

    final items = DiseaseKnowledgeBase.allDiseases.where((d) {
      if (_selectedCrop != null && d.crop != _selectedCrop) return false;
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return d.nameEn.toLowerCase().contains(q) ||
          d.nameUr.contains(q) ||
          d.descriptionEn.toLowerCase().contains(q) ||
          d.descriptionUr.contains(q);
    }).toList();

    return Column(
      children: [
        BrandHeader(appState: widget.appState, titleOverride: s.libraryTitle),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Column(
            children: [
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: s.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(s.filterAll),
                        selected: _selectedCrop == null,
                        selectedColor: AppColors.softYellow,
                        onSelected: (_) => setState(() => _selectedCrop = null),
                      ),
                    ),
                    ...CropType.values.map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          avatar: Icon(c.icon, size: 16, color: c.accentColor),
                          label: Text(c.label(isUrdu: isUrdu)),
                          selected: _selectedCrop == c,
                          selectedColor: c.accentColor.withValues(alpha: 0.18),
                          onSelected: (_) => setState(() => _selectedCrop = c),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final d = items[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: CircleAvatar(
                    backgroundColor: d.severity.softBackground,
                    child: Icon(d.crop.icon, color: d.severity.color),
                  ),
                  title: Text(
                    d.name(isUrdu: isUrdu),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        d.description(isUrdu: isUrdu),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          SeverityBadge(severity: d.severity, isUrdu: isUrdu),
                          const SizedBox(width: 8),
                          Text(
                            d.crop.label(isUrdu: isUrdu),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AdvisoryScreen(
                          appState: widget.appState,
                          advisory: d,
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
}
