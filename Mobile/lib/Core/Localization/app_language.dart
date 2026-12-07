import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:medlink/Core/Localization/arabic_strings.dart';

/// The language of the app, saved on the phone.
class AppLanguage {
  static const _key = 'app_language';
  static const _storage = FlutterSecureStorage();

  static final ValueNotifier<Locale> locale = ValueNotifier(
    const Locale('en'),
  );

  static bool get isArabic => locale.value.languageCode == 'ar';

  static Future<void> load() async {
    try {
      final saved = await _storage.read(key: _key);
      if (saved == 'ar') locale.value = const Locale('ar');
    } catch (_) {
      // English stays if the saved choice cannot be read.
    }
  }

  static Future<void> toggle() async {
    locale.value = Locale(isArabic ? 'en' : 'ar');

    try {
      await _storage.write(key: _key, value: locale.value.languageCode);
    } catch (_) {
      // The choice still applies until the app is closed.
    }
  }
}

extension Translate on String {
  /// The text in the current language, or unchanged if it has no translation,
  /// like names and messages coming from the server.
  String get tr {
    if (!AppLanguage.isArabic) return this;

    return arabicStrings[this] ??
        arabicStrings[replaceFirst('Exception: ', '')] ??
        this;
  }

  /// Like [tr], then fills the {placeholders}.
  String trp(Map<String, Object> values) {
    var text = tr;
    values.forEach((key, value) => text = text.replaceAll('{$key}', '$value'));
    return text;
  }
}
