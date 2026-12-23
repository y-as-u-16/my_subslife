import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:subslife/app/app.dart';
import 'package:subslife/app/app_dependencies.dart';
import 'package:subslife/app/launch_splash.dart';
import 'package:subslife/core/database/app_database.dart';
import 'package:subslife/core/firebase/firebase_config.dart';
import 'package:subslife/features/settings/data/firebase_cloud_sync_service.dart';

Future<void> main() async {
  final launch = Stopwatch()..start();
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ja_JP');
  await initializeDateFormatting('en_US');

  // Firebase の設定値は .env から読むため、順番を入れ替えられない。
  await dotenv.load();
  await Firebase.initializeApp(options: FirebaseConfig.currentPlatform);

  final dependencies = AppDependencies(
    database: AppDatabase(),
    cloud: FirebaseCloudSyncService(
      firestore: FirebaseFirestore.instance,
      auth: FirebaseAuth.instance,
    ),
  );
  await dependencies.cloudSync.initialize();
  await dependencies.ads.initialize();

  runApp(
    SubsLifeApp(
      dependencies: dependencies,
      splashHold: LaunchSplash.holdAfter(launch.elapsed),
    ),
  );
}
