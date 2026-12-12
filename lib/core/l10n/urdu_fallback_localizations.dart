import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart' show Locale, LocalizationsDelegate;
import 'package:material_ui/material_ui.dart' as material;

class UrduMaterialLocalizationsDelegate
    extends LocalizationsDelegate<material.MaterialLocalizations> {
  const UrduMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ur';

  @override
  Future<material.MaterialLocalizations> load(Locale locale) =>
      material.DefaultMaterialLocalizations.load(locale);

  @override
  bool shouldReload(UrduMaterialLocalizationsDelegate old) => false;
}

class UrduCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<cupertino.CupertinoLocalizations> {
  const UrduCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ur';

  @override
  Future<cupertino.CupertinoLocalizations> load(Locale locale) =>
      cupertino.DefaultCupertinoLocalizations.load(locale);

  @override
  bool shouldReload(UrduCupertinoLocalizationsDelegate old) => false;
}
