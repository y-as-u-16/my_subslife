import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subslife/app/app.dart';
import 'package:subslife/app/app_dependencies.dart';
import 'package:subslife/core/database/app_database.dart';

import 'fake_ads.dart';
import 'fake_rates.dart';
import 'legacy_database.dart';

/// 本物の SQLite につないだアプリ全体を起動する。
class TestApp {
  TestApp(this.database);

  static final now = DateTime(2025, 6, 18, 10);

  final LegacyDatabase database;
  final _appDatabase = AppDatabase();
  int _clockReads = 0;

  /// 為替レートの配信元。はじめは圏外。
  final server = FakeFrankfurter();

  /// 起動してから、時計をどれだけ進めたか。
  Duration elapsed = Duration.zero;

  static Future<TestApp> prepare({
    Map<String, Object> preferences = const {},
  }) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues(preferences);
    _ignoreAds();
    await _loadFont();
    return TestApp(await LegacyDatabase.prepare());
  }

  Future<void> launch(
    WidgetTester tester, {
    Size size = const Size(430, 1800),
    List<Locale> deviceLocales = const [Locale('ja', 'JP')],
    bool settles = true,
    FakeAds? ads,
  }) async {
    tester.platformDispatcher.localesTestValue = deviceLocales;
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // テスト用の時間の中で開いた接続は、テストが終わると閉じられなくなる。
    await tester.runAsync(() => _appDatabase.connection);
    final fakeAds = ads ?? FakeAds(adUnitId: '');
    final dependencies = await AppDependencies.prepare(
      database: _appDatabase,
      clock: _tick,
      ads: fakeAds.service,
      consent: fakeAds.consent,
      tracking: fakeAds.tracking,
      rates: server,
    );
    await tester.pumpWidget(SubsLifeApp(dependencies: dependencies));
    if (settles) await settle(tester);
  }

  // 止まった時計だと、フォームを開いた時刻と保存した時刻が同じになってしまう。
  DateTime _tick() => now.add(elapsed + Duration(milliseconds: _clockReads++));

  Future<List<Map<String, Object?>>> rows(
    WidgetTester tester,
    String table,
  ) async => (await tester.runAsync(() => database.rows(table)))!;

  Future<void> dispose() async {
    await _appDatabase.close();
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
    await (FontLoader('Roboto')..addFont(Future.value(bytes))).load();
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

/// アプリを裏に回してから戻す。裏にいる間に [whileAway] を行う。
void leaveAndReturn(WidgetTester tester, {required VoidCallback whileAway}) {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  whileAway();
  for (final state in [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}
