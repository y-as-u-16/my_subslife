import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:subslife/app/app_dependencies.dart';
import 'package:subslife/app/day_change_watcher.dart';
import 'package:subslife/app/launch_splash.dart';
import 'package:subslife/app/main_screen.dart';
import 'package:subslife/core/theme/app_theme.dart';
import 'package:subslife/features/expense/presentation/expense_form_screen.dart';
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
      Provider.value(value: dependencies.cloudSync),
      Provider.value(value: dependencies.clock),
      Provider.value(value: dependencies.dayChanges),
      Provider.value(value: dependencies.ads),
    ],
    child: MaterialApp(
      title: 'SubsLife',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      locale: const Locale('ja', 'JP'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ja', 'JP'), Locale('en', 'US')],
      builder: (_, child) => LaunchSplash(
        hold: splashHold,
        child: child ?? const SizedBox.shrink(),
      ),
      home: DayChangeWatcher(
        dayChanges: dependencies.dayChanges,
        child: const MainScreen(),
      ),
      routes: {
        '/subscription-form': (_) => const SubscriptionFormScreen(),
        '/expense-form': (_) => const ExpenseFormScreen(),
      },
      debugShowCheckedModeBanner: false,
    ),
  );
}
