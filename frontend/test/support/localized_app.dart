import 'package:flutter/material.dart';
import 'package:subslife/core/l10n/l10n.dart';

const japanese = Locale('ja');
const english = Locale('en');

/// 部品だけを、決まった言語で表示する。
class LocalizedApp extends StatelessWidget {
  const LocalizedApp({
    required this.home,
    this.locale = japanese,
    this.theme,
    super.key,
  });

  final Widget home;
  final Locale locale;
  final ThemeData? theme;

  @override
  Widget build(BuildContext context) => MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: theme,
    home: home,
  );
}
