import 'dart:async';

import 'package:subslife/core/time/clock.dart';
import 'package:subslife/core/time/date_only.dart';

/// アプリを開いたまま日付が変わったことを、今日や今月を出す画面へ伝える。
class DayChanges {
  DayChanges(this._clock) : _today = _clock();

  final Clock _clock;
  final _controller = StreamController<void>.broadcast(sync: true);
  DateTime _today;

  Stream<void> get stream => _controller.stream;

  Duration get untilMidnight {
    final now = _clock();
    return DateTime(now.year, now.month, now.day + 1).difference(now);
  }

  void check() {
    final now = _clock();
    if (now.isSameDate(_today)) return;
    _today = now;
    _controller.add(null);
  }
}
