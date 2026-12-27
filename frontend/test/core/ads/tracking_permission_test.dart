import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/ads/tracking_permission.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const permission = TrackingPermission();

  void answer(Future<Object?>? Function(MethodCall call) handler) {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(trackingPermissionChannel, handler);
    addTearDown(
      () => messenger.setMockMethodCallHandler(trackingPermissionChannel, null),
    );
  }

  for (final (name, state, expected) in [
    ('答えていない人には聞く', {'isNotDetermined': true}, true),
    ('答えた人には聞かない', {'isNotDetermined': false}, false),
    (
      'GDPR の対象外なら、同意の記録が無くても聞く',
      {'isNotDetermined': true, 'gdprApplies': 0, 'purposeConsents': null},
      true,
    ),
    (
      'GDPR の対象で、目的 1 に同意した人には聞く',
      {'isNotDetermined': true, 'gdprApplies': 1, 'purposeConsents': '1000'},
      true,
    ),
    (
      'GDPR の対象で、目的 1 を断った人には聞かない',
      {'isNotDetermined': true, 'gdprApplies': 1, 'purposeConsents': '0111'},
      false,
    ),
    (
      'GDPR の対象で、同意の記録が空の人には聞かない',
      {'isNotDetermined': true, 'gdprApplies': 1, 'purposeConsents': ''},
      false,
    ),
    (
      'GDPR の対象で、同意の記録が無い人には聞かない',
      {'isNotDetermined': true, 'gdprApplies': 1, 'purposeConsents': null},
      false,
    ),
  ]) {
    test(name, () async {
      answer((_) async => state);

      expect(await permission.needsAnswer(), expected);
    });
  }

  test('iOS 側が失敗を返したら聞かない', () async {
    answer((_) async => throw PlatformException(code: 'failed'));

    expect(await permission.needsAnswer(), isFalse);
  });

  test('iOS 側に受け口が無ければ聞かない', () async {
    expect(await permission.needsAnswer(), isFalse);
  });

  test('iOS 側に確認を頼む', () async {
    final calls = <String>[];
    answer((call) async {
      calls.add(call.method);
      return null;
    });

    await permission.request();

    expect(calls, ['request']);
  });

  test('iOS 側の受け口と名前がそろっている', () {
    final swift = File('ios/Runner/AppDelegate.swift').readAsStringSync();

    for (final name in [
      'name: "${trackingPermissionChannel.name}"',
      'case "state":',
      'case "request":',
      '"isNotDetermined":',
      '"gdprApplies":',
      '"purposeConsents":',
    ]) {
      expect(swift, contains(name));
    }
  });

  test('追跡の説明文が、日本語と英語の両方にある', () {
    const key = 'NSUserTrackingUsageDescription';
    String read(String language) =>
        File('ios/Runner/$language.lproj/InfoPlist.strings').readAsStringSync();

    expect(read('ja'), contains('$key = "あなたの興味に合った広告'));
    expect(read('en'), contains('$key = "Used to show ads'));
    expect(
      File('ios/Runner/Info.plist').readAsStringSync(),
      contains('<key>$key</key>'),
    );
    final project = File(
      'ios/Runner.xcodeproj/project.pbxproj',
    ).readAsStringSync();
    expect(project, contains('InfoPlist.strings in Resources'));
    expect(project, contains('path = ja.lproj/InfoPlist.strings'));
    expect(project, contains('path = en.lproj/InfoPlist.strings'));
  });
}
