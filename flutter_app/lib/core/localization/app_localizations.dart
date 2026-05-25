import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  final Locale locale;
  Map<String, String> _strings = {};

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  Future<bool> load() async {
    final jsonString = await rootBundle.loadString(
      'assets/translations/${locale.languageCode}.json',
    );
    final Map<String, dynamic> jsonMap = json.decode(jsonString);
    _strings = jsonMap.map((key, value) => MapEntry(key, value.toString()));
    return true;
  }

  String translate(String key) => _strings[key] ?? key;

  String get appName => translate('app_name');
  String get pasteLinkHint => translate('paste_link');
  String get download => translate('download');
  String get cancel => translate('cancel');
  String get quality => translate('quality');
  String get format => translate('format');
  String get videoInfo => translate('video_info');
  String get duration => translate('duration');
  String get channel => translate('channel');
  String get views => translate('views');
  String get downloading => translate('downloading');
  String get downloadComplete => translate('download_complete');
  String get downloadFailed => translate('download_failed');
  String get invalidUrl => translate('invalid_url');
  String get history => translate('history');
  String get noHistory => translate('no_history');
  String get delete => translate('delete');
  String get open => translate('open');
  String get settings => translate('settings');
  String get darkMode => translate('dark_mode');
  String get language => translate('language');
  String get rateLimit => translate('rate_limit');
  String get savedToGallery => translate('saved_to_gallery');
  String get preparing => translate('preparing');
  String get fetchingInfo => translate('fetching_info');
  String get selectQuality => translate('select_quality');
  String get fileSize => translate('file_size');
  String get speed => translate('speed');
  String get eta => translate('eta');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'uz', 'ru'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
