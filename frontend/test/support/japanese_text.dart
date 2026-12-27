import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _japanese = RegExp(r'[\u3000-\u30ff\u3400-\u9fff\uff00-\uffef]');

bool hasJapanese(String text) => _japanese.hasMatch(text);

/// 画面に出ている文字・入力欄のヒント・読み上げのうち、日本語を含むもの。
Set<String> japaneseOnScreen(WidgetTester tester) {
  final texts = <String>{
    for (final text in tester.widgetList<RichText>(find.byType(RichText)))
      text.text.toPlainText(),
    for (final tooltip in tester.widgetList<Tooltip>(find.byType(Tooltip)))
      ?tooltip.message,
    for (final semantics in tester.widgetList<Semantics>(
      find.byType(Semantics),
    )) ...[
      ?semantics.properties.label,
      ?semantics.properties.value,
      ?semantics.properties.hint,
    ],
  };
  return texts.where(hasJapanese).toSet();
}
