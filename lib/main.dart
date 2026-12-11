import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';
import 'services/app_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.init();
  runApp(FasalShifaApp(appState: appState));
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
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            return Directionality(
              textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: !appState.initialized
              ? const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryGreen,
                    ),
                  ),
                )
              : (appState.farmer == null
                  ? AuthScreen(appState: appState)
                  : MainShell(appState: appState)),
        );
      },
    );
  }
}
