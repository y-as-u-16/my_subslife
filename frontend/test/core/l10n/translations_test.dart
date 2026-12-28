import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/l10n/l10n.dart';

import '../../support/japanese_text.dart';

/// 訳の抜けは、アプリでは英語が黙って出るだけで、エラーにならない。
void main() {
  final english = _readArb('en');
  final japanese = _readArb('ja');

  test('日本語と英語に、同じ文言がそろっている', () {
    expect(japanese.keys.toSet(), english.keys.toSet());
  });

  test('空の訳が無い', () {
    for (final arb in [english, japanese]) {
      expect(arb.entries.where((entry) => entry.value.trim().isEmpty), isEmpty);
    }
  });

  test('差し込む値が、日本語と英語で同じ', () {
    for (final MapEntry(:key, :value) in english.entries) {
      expect(_placeholders(japanese[key]!), _placeholders(value), reason: key);
    }
  });

  test('英語の文言に日本語が混ざっていない', () {
    final mixed = english.entries.where(
      (entry) =>
          entry.key != 'settingsLanguageJapanese' && hasJapanese(entry.value),
    );
    expect(mixed, isEmpty);
  });

  test('日本語の文言が、英語のまま残っていない', () {
    const sameInEveryLanguage = {
      'amountUsd',
      'settingsLanguageEnglish',
      'subscriptionStatusCount',
    };
    final untranslated = japanese.entries.where(
      (entry) =>
          !sameInEveryLanguage.contains(entry.key) && !hasJapanese(entry.value),
    );
    expect(untranslated, isEmpty);
  });

  test('英語の件数と日数は、1 のときだけ形が変わる', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect([0, 1, 2].map(l10n.commonCount), ['0 items', '1 item', '2 items']);
    expect([1, 2].map(l10n.homeDaysLeft), ['tomorrow', 'in 2 days']);
  });

  test('画面のコードに、日本語の文言や日付の形を直接書かない', () {
    final violations = [
      for (final file in _screenSources())
        for (final (index, line) in file.readAsLinesSync().indexed)
          if (_isHardCoded(file.path, line))
            '${file.path}:${index + 1}: ${line.trim()}',
    ];
    expect(violations, isEmpty, reason: '文言は lib/core/l10n の ARB に足してください');
  });

  test('iOS に登録した言語が、アプリの対応言語とそろっている', () {
    final supported = {
      for (final locale in AppLocalizations.supportedLocales)
        locale.languageCode,
    };
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    final registered = RegExp(
      r'<key>CFBundleLocalizations</key>\s*<array>(.*?)</array>',
      dotAll: true,
    ).firstMatch(plist)![1]!;
    final project = File(
      'ios/Runner.xcodeproj/project.pbxproj',
    ).readAsStringSync();

    expect({
      for (final match in RegExp(
        '<string>(.*?)</string>',
      ).allMatches(registered))
        match[1],
    }, supported);
    expect(
      project,
      contains(
        'developmentRegion = '
        '${AppLocalizations.supportedLocales.first.languageCode};',
      ),
      reason: '対応していない言語の端末で、アプリと iOS の文言を同じ言語にするため',
    );
  });
}

Map<String, String> _readArb(String language) {
  final source = File('lib/core/l10n/app_$language.arb').readAsStringSync();
  return {
    for (final MapEntry(:key, :value)
        in (jsonDecode(source) as Map<String, Object?>).entries)
      if (!key.startsWith('@')) key: value! as String,
  };
}

Set<String> _placeholders(String message) => {
  // 複数形の「=1{tomorrow}」の中身は、差し込む値ではない。
  for (final match in RegExp(r'(?<!=\d|other)\{(\w+)[,}]').allMatches(message))
    match[1]!,
};

// 開発者だけが読むログと例外の文は、翻訳しない。
const _developerOnly = [
  '/core/ads/',
  '/core/database/',
  '/core/l10n/generated/',
  '/core/repository/',
  '/data/',
];

Iterable<File> _screenSources() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .where((file) => file.path.endsWith('.dart'))
    .where((file) => !_developerOnly.any(file.path.contains));

// 言語を固定すると、切り替えてもその部品だけ前の言語が残る。
final _fixedLocale = RegExp(r'''\bLocale\(\s*['"]|\blocale:\s*['"]''');

bool _isHardCoded(String path, String line) {
  final code = line.split(RegExp(r'(^|\s)//')).first;
  return hasJapanese(code) ||
      (code.contains(RegExp(r'\b(Date|Number)Format\b')) &&
          !path.contains('/core/format/')) ||
      code.contains(_fixedLocale);
}
