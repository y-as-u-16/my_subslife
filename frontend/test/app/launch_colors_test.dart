import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/app/launch_mark.dart';
import 'package:subslife/core/theme/app_colors.dart';

/// OS の起動画面は Dart の色を読めず、同じ値を別々に書いている。ずれると起動のときに色がちらつく。
void main() {
  const schemes = [
    (name: 'ライト', colors: AppColors.light, isDark: false),
    (name: 'ダーク', colors: AppColors.dark, isDark: true),
  ];

  for (final (:name, :colors, :isDark) in schemes) {
    final mark = {
      'track': _hex(LaunchMark.trackOf(colors)),
      'arc': _hex(colors.key),
      'coin': _hex(colors.coin),
    };

    test('Android の起動画面の色がアプリとそろっている（$name）', () {
      final values = isDark ? 'values-night' : 'values';
      final xml = File(
        'android/app/src/main/res/$values/launch_colors.xml',
      ).readAsStringSync();

      final found = {
        for (final match in RegExp(
          r'name="launch_(\w+)">(#\w+)<',
        ).allMatches(xml))
          match[1]!: match[2]!,
      };

      expect(found, {'background': _hex(colors.background), ...mark});
    });

    test('iOS の起動画面の地がアプリとそろっている（$name）', () {
      final json =
          jsonDecode(
                File(
                  'ios/Runner/Assets.xcassets/LaunchBackground.colorset/Contents.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      final entry = (json['colors'] as List)
          .cast<Map<String, dynamic>>()
          .singleWhere((e) => e.containsKey('appearances') == isDark);
      final components =
          (entry['color'] as Map<String, dynamic>)['components']
              as Map<String, dynamic>;
      final found = [
        for (final key in ['red', 'green', 'blue'])
          (components[key] as String).substring(2),
      ].join();

      expect('#$found', _hex(colors.background));
    });

    test('マークの元の絵の色がアプリとそろっている（$name）', () {
      final svg = File(
        '../design/LaunchMark${isDark ? '-dark' : ''}.svg',
      ).readAsStringSync();

      final found = [
        for (final match in RegExp('#[0-9A-F]{6}').allMatches(svg)) match[0],
      ];

      expect(found, [mark['track'], mark['arc'], mark['coin']]);
    });
  }
}

String _hex(Color color) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}
