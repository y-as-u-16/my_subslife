import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:subslife/app/app.dart';
import 'package:subslife/app/app_dependencies.dart';
import 'package:subslife/app/launch_splash.dart';
import 'package:subslife/core/database/app_database.dart';

Future<void> main() async {
  final launch = Stopwatch()..start();
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ja_JP');
  await initializeDateFormatting('en_US');

  await dotenv.load();

  final dependencies = AppDependencies(database: AppDatabase());
  // 最初の描画のあとに読むと、別の言語の画面が一瞬見えてしまう。
  await dependencies.language.load();
  await dependencies.ads.initialize();

  runApp(
    SubsLifeApp(
      dependencies: dependencies,
      splashHold: LaunchSplash.holdAfter(launch.elapsed),
    ),
  );
}
