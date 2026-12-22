import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subslife/main.dart';
import 'package:subslife/core/database/database_service.dart';

import 'legacy_database.dart';

/// 本物の SQLite につないだアプリ全体を起動する。
class TestApp {
  TestApp(this.database);

  final LegacyDatabase database;

  static Future<TestApp> prepare({
    Map<String, Object> preferences = const {},
  }) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('ja_JP');
    await initializeDateFormatting('en_US');
    SharedPreferences.setMockInitialValues(preferences);
    _ignoreAds();
    await _loadFont();
    return TestApp(await LegacyDatabase.prepare());
  }

  Future<void> launch(
    WidgetTester tester, {
    Size size = const Size(430, 1800),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SubsLifeApp());
    await settle(tester);
  }

  Future<void> dispose() async {
    await DatabaseService().close();
    database.dispose();
  }

  // 広告の引数は専用の符号化を使うため、中身を読まずに成功だけを返す。
  static void _ignoreAds() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(
          'plugins.flutter.io/google_mobile_ads',
          (_) async => const StandardMethodCodec().encodeSuccessEnvelope(null),
        );
  }

  // テスト既定の書体は英数字も全角幅で、実機では収まる行があふれてしまう。
  static Future<void> _loadFont() async {
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    final font = File(
      '$flutterRoot/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
    );
    final bytes = ByteData.sublistView(font.readAsBytesSync());
    await (FontLoader('Hiragino Sans')..addFont(Future.value(bytes))).load();
  }
}

/// DB の読み書きとアニメーションが終わるまで進める。
///
/// 読み込み中の表示は止まらないアニメーションなので pumpAndSettle は使えない。
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 150));
  }
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await settle(tester);
}

/// 通知は 4 秒間、画面下のボタンに重なる。
Future<void> waitForSnackBarToClose(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await settle(tester);
}

/// 下のタブを押す。画面の中に同じ文言があっても、最後のものがタブになる。
Future<void> openTab(WidgetTester tester, String label) =>
    tapAndSettle(tester, find.text(label).last);

String isoDate(DateTime date) => date.toIso8601String();
