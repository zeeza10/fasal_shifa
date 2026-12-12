import 'package:material_ui/material_ui.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../services/app_state.dart';
import '../widgets/brand_header.dart';

class ProfileScreen extends StatefulWidget {
  final AppState appState;

  const ProfileScreen({super.key, required this.appState});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _serverCtrl;

  @override
  void initState() {
    super.initState();
    _serverCtrl = TextEditingController(text: widget.appState.serverUrl);
  }

  @override
  void dispose() {
    _serverCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.appState.isUrdu;
    final s = AppStrings(isUrdu: isUrdu);
    final farmer = widget.appState.farmer;

    return Column(
      children: [
        BrandHeader(appState: widget.appState, titleOverride: s.profileTitle),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Farmer Info Card
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.softYellow,
                    child: Icon(
                      Icons.person_rounded,
                      color: AppColors.harvestOrange,
                      size: 30,
                    ),
                  ),
                  title: Text(
                    farmer?.name ?? 'Farmer',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                    ),
                  ),
                  subtitle: Text(
                    '${farmer?.district ?? ''} • ${farmer?.phone ?? ''}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Language Toggle
              Card(
                child: ListTile(
                  leading: const Icon(Icons.translate_rounded,
                      color: AppColors.primaryGreen),
                  title: Text(s.languageLabel,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(isUrdu ? 'اردو (RTL)' : 'English (LTR)'),
                  trailing: FilledButton(
                    onPressed: widget.appState.toggleLanguage,
                    child: Text(s.switchLanguage),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Offline Mode Simulation Switch (great for live professor demo)
              Card(
                child: SwitchListTile(
                  secondary: Icon(
                    widget.appState.simulateOffline
                        ? Icons.offline_bolt_rounded
                        : Icons.wifi_rounded,
                    color: widget.appState.simulateOffline
                        ? AppColors.amberGold
                        : AppColors.primaryGreen,
                  ),
                  title: Text(s.offlineSimLabel,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(s.offlineSimSub),
                  value: widget.appState.simulateOffline,
                  onChanged: widget.appState.setSimulateOffline,
                ),
              ),
              const SizedBox(height: 10),

              // FastAPI Sync Configuration
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.serverUrlLabel,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _serverCtrl,
                              decoration: const InputDecoration(
                                hintText: 'https://api.example.com',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () async {
                              final saved = await widget.appState
                                  .setServerUrl(_serverCtrl.text);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(saved
                                      ? isUrdu
                                          ? 'محفوظ کر لیا گیا'
                                          : 'Saved'
                                      : s.serverUrlHttpsRequired),
                                ),
                              );
                            },
                            child: Text(isUrdu ? 'محفوظ' : 'Save'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Technical / Academic Info Badge
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.softMint,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                      color: AppColors.primaryGreen.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.aiEngineInfo,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForest,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isUrdu
                          ? 'فصلوں کی رہنمائی: کپاس، گندم، گنا، مکئی، لیموں (20 معلوماتی کلاسز) • اے آئی تشخیص موجود نہیں'
                          : 'Crop guides: Cotton, Wheat, Sugarcane, Maize, Lemon (20 advisory classes) • No AI diagnosis model installed',
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: widget.appState.signOut,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.alertRed,
                  side: const BorderSide(color: AppColors.alertRed),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: Text(s.logoutBtn),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
