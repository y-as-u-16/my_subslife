import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 部品の最低版が本体より新しいと、古い iOS に入れられるのに起動で落ちる（#38）。
void main() {
  test('iOS の最低版がアプリ本体と部品でそろっている', () {
    final project = File(
      'ios/Runner.xcodeproj/project.pbxproj',
    ).readAsStringSync();
    final podfile = File('ios/Podfile').readAsStringSync();

    final appVersions = _versions(
      project,
      r'IPHONEOS_DEPLOYMENT_TARGET = ([\d.]+);',
    );
    final podVersions = _versions(
      podfile,
      r'''^platform :ios, ['"]([\d.]+)['"]''',
    );

    expect(appVersions, hasLength(1));
    expect(podVersions, appVersions);
  });

  test('Podfile で部品の最低版を上書きしない（platform の値を引き継ぐ）', () {
    final activeLines = File(
      'ios/Podfile',
    ).readAsLinesSync().where((line) => !line.trimLeft().startsWith('#'));

    expect(
      activeLines,
      everyElement(isNot(contains('IPHONEOS_DEPLOYMENT_TARGET'))),
    );
  });

  test('AppFrameworkInfo.plist に最低版を書かない（ビルドのときに Flutter が入れる）', () {
    final plist = File('ios/Flutter/AppFrameworkInfo.plist').readAsStringSync();

    expect(plist, isNot(contains('MinimumOSVersion')));
  });
}

Set<String> _versions(String source, String pattern) => {
  for (final match in RegExp(pattern, multiLine: true).allMatches(source))
    match[1]!,
};
