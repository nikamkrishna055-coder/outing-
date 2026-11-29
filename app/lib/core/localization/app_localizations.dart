import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  AppLocalizations(this.locale, this.messages);
  final Locale locale;
  final Map<String, String> messages;
  String t(String key, [Map<String, String> args = const {}]) {
    var value = messages[key] ?? key;
    for (final entry in args.entries) { value = value.replaceAll('{${entry.key}}', entry.value); }
    return value;
  }
  static const delegate = _AppLocalizationsDelegate();
  static const supportedLocales = [Locale('en')];
}
class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();
  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.contains(locale);
  @override
  Future<AppLocalizations> load(Locale locale) async {
    final messages = <String, String>{};
    for (final catalog in ['core', 'account', 'events']) {
      final json = await rootBundle.loadString('l10n/${catalog}_en.json');
      messages.addAll((jsonDecode(json) as Map<String, dynamic>).map((key, value) => MapEntry(key, value.toString())));
    }
    return AppLocalizations(locale, messages);
  }
  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) => false;
}
extension AgreeGoLocalizationContext on BuildContext {
  AppLocalizations get l10n => Localizations.of<AppLocalizations>(this, AppLocalizations)!;
}
