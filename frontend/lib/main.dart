import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:subslife/core/firebase/firebase_config.dart';
import 'package:subslife/core/theme/app_theme.dart';
import 'package:subslife/features/subscription/presentation/subscription_provider.dart';
import 'package:subslife/features/expense/presentation/expense_provider.dart';
import 'package:subslife/features/budget/presentation/budget_provider.dart';
import 'package:subslife/app/main_screen.dart';
import 'package:subslife/features/subscription/presentation/subscription_form_screen.dart';
import 'package:subslife/features/expense/presentation/expense_form_screen.dart';
import 'package:subslife/features/settings/data/hybrid_database_service.dart';
import 'package:subslife/core/ads/ad_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ja_JP', null);
  await initializeDateFormatting('en_US', null);

  // 環境変数の読み込み
  await dotenv.load(fileName: ".env");

  // Firebase初期化（設定完了後にコメントアウト解除）
  await Firebase.initializeApp(options: FirebaseConfig.currentPlatform);

  // データベースサービス初期化
  await HybridDatabaseService().initialize();

  // AdMob初期化
  await AdService().initialize();

  // 開発中のため、データベースをリセット（本番では削除）
  // await DatabaseService().deleteDatabase();

  runApp(const SubsLifeApp());
}

class SubsLifeApp extends StatelessWidget {
  const SubsLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        ChangeNotifierProvider(create: (_) => BudgetProvider()),
      ],
      child: MaterialApp(
        title: 'SubsLife',
        theme: AppTheme.lightTheme,
        locale: const Locale('ja', 'JP'),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ja', 'JP'), Locale('en', 'US')],
        home: const MainScreen(),
        routes: {
          '/subscription-form': (context) => const SubscriptionFormScreen(),
          '/expense-form': (context) => const ExpenseFormScreen(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
