import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fasal_shifa/main.dart';
import 'package:fasal_shifa/core/l10n/app_strings.dart';
import 'package:fasal_shifa/screens/auth_screen.dart';
import 'package:fasal_shifa/screens/scan_screen.dart';
import 'package:fasal_shifa/screens/splash_screen.dart';
import 'package:fasal_shifa/services/app_state.dart';

void main() {
  testWidgets('FasalShifaApp supports Urdu and English localization', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    addTearDown(appState.dispose);
    await tester.pumpWidget(FasalShifaApp(appState: appState));
    expect(find.byType(SplashScreen), findsOneWidget);

    await appState.init();
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await appState.setLanguage(isUrdu: false);
    await tester.pumpAndSettle();

    expect(find.byType(AuthScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('scan screen offers front and rear camera choices', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    addTearDown(appState.dispose);
    await appState.init();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScanScreen(appState: appState),
        ),
      ),
    );
    final strings = AppStrings(isUrdu: appState.isUrdu);
    final cameraButton = find.text(strings.cameraBtn);
    for (var scroll = 0;
        scroll < 8 && cameraButton.evaluate().isEmpty;
        scroll++) {
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
    }
    expect(cameraButton, findsOneWidget);
    await tester.pumpAndSettle();
    await tester.tap(cameraButton);
    await tester.pumpAndSettle();

    expect(find.text(strings.frontCameraLabel), findsOneWidget);
    expect(find.text(strings.rearCameraLabel), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
