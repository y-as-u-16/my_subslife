import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:subslife/app/app_dependencies.dart';
import 'package:subslife/app/main_screen.dart';
import 'package:subslife/core/theme/app_theme.dart';
import 'package:subslife/features/expense/presentation/expense_form_screen.dart';
import 'package:subslife/features/subscription/presentation/subscription_form_screen.dart';

class SubsLifeApp extends StatelessWidget {
  const SubsLifeApp({required this.dependencies, super.key});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider.value(value: dependencies.subscriptions),
      Provider.value(value: dependencies.expenses),
      Provider.value(value: dependencies.budget),
      Provider.value(value: dependencies.cloudSync),
      Provider.value(value: dependencies.clock),
      Provider.value(value: dependencies.start),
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
      home: const MainScreen(),
      routes: {
        '/subscription-form': (_) => const SubscriptionFormScreen(),
        '/expense-form': (_) => const ExpenseFormScreen(),
      },
      debugShowCheckedModeBanner: false,
    ),
  );
}
