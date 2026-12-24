import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:subslife/core/time/day_changes.dart';

/// 0 時を過ぎたときと、アプリに戻ってきたときに、日付の変化を調べる。
class DayChangeWatcher extends StatefulWidget {
  const DayChangeWatcher({
    required this.dayChanges,
    required this.child,
    super.key,
  });

  final DayChanges dayChanges;
  final Widget child;

  @override
  State<DayChangeWatcher> createState() => _DayChangeWatcherState();
}

class _DayChangeWatcherState extends State<DayChangeWatcher> {
  late final AppLifecycleListener _lifecycle;
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    // 裏にいる間はタイマーが止まるので、戻ってきたときにも調べる。
    _lifecycle = AppLifecycleListener(onResume: _check);
    _waitForMidnight();
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _check() {
    widget.dayChanges.check();
    _waitForMidnight();
  }

  void _waitForMidnight() {
    _midnight?.cancel();
    _midnight = Timer(widget.dayChanges.untilMidnight, _check);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
