import 'package:material_ui/material_ui.dart' hide GlobalMaterialLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'core/l10n/urdu_fallback_localizations.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';
import 'screens/splash_screen.dart';
import 'services/app_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  runApp(FasalShifaApp(appState: appState));
  await appState.init();
}

class FasalShifaApp extends StatelessWidget {
  final AppState appState;

  const FasalShifaApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final isUrdu = appState.isUrdu;
        return MaterialApp(
          title: 'FasalShifa • فصل شفا',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.buildTheme(isUrdu: isUrdu),
          locale: isUrdu ? const Locale('ur', 'PK') : const Locale('en', 'US'),
          supportedLocales: const [
            Locale('ur', 'PK'),
            Locale('en', 'US'),
          ],
          localizationsDelegates: const [
            // Flutter's delegates are required here despite SDK deprecations.
            // ignore: deprecated_member_use
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            // ignore: deprecated_member_use
            GlobalCupertinoLocalizations.delegate,
            UrduMaterialLocalizationsDelegate(),
            UrduCupertinoLocalizationsDelegate(),
          ],
          builder: (context, child) {
            return Directionality(
              textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: !appState.initialized
              ? SplashScreen(isUrdu: isUrdu)
              : (appState.farmer == null
                  ? AuthScreen(appState: appState)
                  : MainShell(appState: appState)),
        );
      },
    );
  }
}
