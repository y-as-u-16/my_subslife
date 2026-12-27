import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subslife/features/settings/domain/app_language.dart';
import 'package:subslife/features/settings/domain/language_repository.dart';

class LanguageRepositoryImpl implements LanguageRepository {
  // 既存の利用者の設定を読むため、キーは変えられない。
  static const _languageKey = 'app_language';

  final _changes = StreamController<void>.broadcast(sync: true);
  AppLanguage _language = AppLanguage.system;

  @override
  AppLanguage get language => _language;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(_languageKey);
      _language = AppLanguage.values.firstWhere(
        (language) => language.value == value,
        orElse: () => AppLanguage.system,
      );
    } on Object catch (error) {
      debugPrint('言語設定の読み込みエラー: $error');
    }
    _changes.add(null);
  }

  @override
  Future<void> setLanguage(AppLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    final isSaved = await prefs.setString(_languageKey, language.value);
    if (!isSaved) throw Exception('端末が言語の保存を受け付けなかった');
    _language = language;
    _changes.add(null);
  }
}
