import 'dart:async';

import 'package:flutter/material.dart';

extension FormValidation on GlobalKey<FormState> {
  /// すべての欄を検証する。だめな欄があれば、いちばん上のものが見える所まで動かす。
  bool validateAndReveal() {
    final invalidFields = currentState?.validateGranularly();
    if (invalidFields == null) return false;
    if (invalidFields.isEmpty) return true;

    final topmost = invalidFields.reduce(
      (a, b) => _topOf(a.context) <= _topOf(b.context) ? a : b,
    );
    unawaited(
      Scrollable.ensureVisible(
        topmost.context,
        alignment: _revealAlignment,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      ),
    );
    return false;
  }
}

/// 欄の上にある見出しも一緒に見えるよう、上端から少し離して止める。
const _revealAlignment = 0.15;

double _topOf(BuildContext context) {
  final box = context.findRenderObject()! as RenderBox;
  return box.localToGlobal(Offset.zero).dy;
}
