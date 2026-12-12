import 'package:material_ui/material_ui.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../models/crop_models.dart';
import '../services/app_state.dart';

class AuthScreen extends StatefulWidget {
  final AppState appState;

  const AuthScreen({super.key, required this.appState});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  bool _isRegister = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _districtCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameCtrl.text.trim().isEmpty
        ? (widget.appState.isUrdu ? 'کسان دوست' : 'Farmer')
        : _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final district = _districtCtrl.text.trim().isEmpty
        ? (widget.appState.isUrdu ? 'پنجاب، پاکستان' : 'Punjab, Pakistan')
        : _districtCtrl.text.trim();

    await widget.appState.signInFarmer(
      FarmerProfile(
        name: name,
        phone: phone,
        district: district,
        isGuest: false,
      ),
    );
  }

  Future<void> _continueAsGuest() async {
    await widget.appState.signInFarmer(
      FarmerProfile(
        name: widget.appState.isUrdu ? 'مہمان کسان' : 'Guest Farmer',
        phone: 'Offline',
        district: widget.appState.isUrdu ? 'پاکستان' : 'Pakistan',
        isGuest: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.appState.isUrdu;
    final s = AppStrings(isUrdu: isUrdu);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: widget.appState.toggleLanguage,
                    icon: const Icon(Icons.translate_rounded, size: 18),
                    label: Text(s.switchLanguage),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryGreen,
                      side: const BorderSide(color: AppColors.primaryGreen),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.deepForest,
                      AppColors.primaryGreen,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.deepGreen.withValues(alpha: 0.14),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: const Icon(
                            Icons.spa_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.appName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                s.appTagline,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.welcomeTitle,
                      style: const TextStyle(
                        color: AppColors.goldenYellow,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.welcomeSubtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.94),
                        fontSize: 13.5,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _chip(
                          'Offline Crop Library',
                          Colors.white.withValues(alpha: 0.14),
                          Colors.white,
                        ),
                        _chip(
                          'Urdu + English',
                          Colors.white.withValues(alpha: 0.14),
                          Colors.white,
                        ),
                        _chip(
                          '5 Crop Guides',
                          Colors.white.withValues(alpha: 0.14),
                          Colors.white,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SegmentedButton<bool>(
                          segments: [
                            ButtonSegment<bool>(
                              value: true,
                              label: Text(s.registerBtn),
                            ),
                            ButtonSegment<bool>(
                              value: false,
                              label: Text(s.loginBtn),
                            ),
                          ],
                          selected: {_isRegister},
                          onSelectionChanged: (v) {
                            setState(() => _isRegister = v.first);
                          },
                        ),
                        const SizedBox(height: 16),
                        if (_isRegister) ...[
                          TextFormField(
                            controller: _nameCtrl,
                            decoration: InputDecoration(
                              labelText: s.nameLabel,
                              prefixIcon: const Icon(Icons.person_outline),
                            ),
                            validator: (val) =>
                                (val == null || val.trim().isEmpty)
                                    ? (isUrdu
                                        ? 'براہ کرم نام درج کریں'
                                        : 'Please enter your name')
                                    : null,
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextFormField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: s.phoneLabel,
                            hintText: '03XX-XXXXXXX',
                            prefixIcon: const Icon(Icons.phone_android_rounded),
                          ),
                          validator: (val) =>
                              (val == null || val.trim().length < 7)
                                  ? (isUrdu
                                      ? 'درست موبائل نمبر درج کریں'
                                      : 'Enter a valid phone number')
                                  : null,
                        ),
                        if (_isRegister) ...[
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _districtCtrl,
                            decoration: InputDecoration(
                              labelText: s.districtLabel,
                              prefixIcon:
                                  const Icon(Icons.location_on_outlined),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _submit,
                          child: Text(_isRegister ? s.registerBtn : s.loginBtn),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _continueAsGuest,
                          icon: const Icon(Icons.offline_bolt_rounded,
                              color: AppColors.harvestOrange),
                          label: Text(
                            s.continueGuestBtn,
                            style: const TextStyle(
                              color: AppColors.deepOrange,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(
                                color: AppColors.harvestOrange),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
