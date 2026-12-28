import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/app/app_dependencies.dart';
import 'package:subslife/app/day_change_watcher.dart';
import 'package:subslife/app/exchange_rates_refresher.dart';
import 'package:subslife/app/launch_splash.dart';
import 'package:subslife/app/main_screen.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/theme/app_theme.dart';
import 'package:subslife/features/currency/presentation/currency_view_model.dart';
import 'package:subslife/features/expense/presentation/expense_form_screen.dart';
import 'package:subslife/features/settings/domain/app_language.dart';
import 'package:subslife/features/settings/presentation/language_view_model.dart';
import 'package:subslife/features/subscription/presentation/subscription_form_screen.dart';

class SubsLifeApp extends StatelessWidget {
  const SubsLifeApp({
    required this.dependencies,
    this.splashHold = Duration.zero,
    super.key,
  });

  final AppDependencies dependencies;

  /// 起動画面の絵を、最初の描画のあとも見せておく長さ。
  final Duration splashHold;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider.value(value: dependencies.subscriptions),
      Provider.value(value: dependencies.expenses),
      Provider.value(value: dependencies.budget),
      Provider.value(value: dependencies.currency),
      Provider.value(value: dependencies.clock),
      Provider.value(value: dependencies.dayChanges),
      ChangeNotifierProvider.value(value: dependencies.adsGate),
      ChangeNotifierProvider(
        create: (_) => LanguageViewModel(repository: dependencies.language),
      ),
      ChangeNotifierProvider(
        create: (_) => CurrencyViewModel(repository: dependencies.currency),
      ),
    ],
    builder: (context, _) => MaterialApp(
      title: 'SubsLife',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      locale: _localeOf(context.watch<LanguageViewModel>().language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (_, child) => LaunchSplash(
        hold: splashHold,
        child: child ?? const SizedBox.shrink(),
      ),
      home: DayChangeWatcher(
        dayChanges: dependencies.dayChanges,
        child: const ExchangeRatesRefresher(child: MainScreen()),
      ),
      routes: {
        '/subscription-form': (_) => const SubscriptionFormScreen(),
        '/expense-form': (_) => const ExpenseFormScreen(),
      },
      debugShowCheckedModeBanner: false,
    ),
  );
}

/// null なら端末の言語に従う。日本語も英語も無い端末では英語になる（l10n.yaml）。
Locale? _localeOf(AppLanguage language) => switch (language) {
  AppLanguage.system => null,
  AppLanguage.japanese || AppLanguage.english => Locale(language.value),
};
