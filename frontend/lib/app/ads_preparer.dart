import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/ads/ads_gate.dart';
import 'package:subslife/core/ads/ads_retry.dart';
import 'package:subslife/features/expense/domain/expense_repository.dart';
import 'package:subslife/features/subscription/domain/subscription_repository.dart';

/// 記録が 1 件以上あって、ホームを開いているときに、広告の準備を始める。
///
/// 何のアプリか分かる前に追跡の許可を聞くと断られやすく、入力の途中に聞くと邪魔になる。
class AdsPreparer extends StatefulWidget {
  const AdsPreparer({required this.isAtHome, required this.child, super.key});

  final bool isAtHome;
  final Widget child;

  @override
  State<AdsPreparer> createState() => _AdsPreparerState();
}

class _AdsPreparerState extends State<AdsPreparer> {
  late final SubscriptionRepository _subscriptions = context.read();
  late final ExpenseRepository _expenses = context.read();
  late final AdsGate _gate = context.read();
  late final AppLifecycleListener _lifecycle;
  late final List<StreamSubscription<Object>> _changes;
  bool _isOnTop = false;
  bool _isPreparing = false;
  bool _hasNewChance = false;
  int _failures = 0;
  Timer? _retry;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _prepare);
    _changes = [
      _subscriptions.changes.listen((_) => _prepare()),
      _expenses.changes.listen((_) => _prepare()),
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // フォームやダイアログが上に重なっている間は false になる。
    _isOnTop = ModalRoute.isCurrentOf(context) ?? true;
    _prepare();
  }

  @override
  void didUpdateWidget(AdsPreparer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _prepare();
  }

  @override
  void dispose() {
    for (final change in _changes) {
      unawaited(change.cancel());
    }
    _lifecycle.dispose();
    _retry?.cancel();
    super.dispose();
  }

  bool get _isReady =>
      mounted &&
      widget.isAtHome &&
      _isOnTop &&
      isAppInForeground &&
      (_subscriptions.snapshot.items.isNotEmpty ||
          _expenses.snapshot.items.isNotEmpty);

  void _prepare() {
    _retry?.cancel();
    _failures = 0;
    unawaited(_prepareWhileReady());
  }

  Future<void> _prepareWhileReady() async {
    if (!_isReady) return;
    // 途中でやめた準備が終わる前に戻ってくることがある。その機会を逃さず、終わってからやり直す。
    _hasNewChance = true;
    if (_isPreparing) return;
    _isPreparing = true;
    var needsRetry = false;
    while (_hasNewChance && _isReady) {
      _hasNewChance = false;
      needsRetry = await _gate.prepare(canInterrupt: () => _isReady);
    }
    _isPreparing = false;
    if (needsRetry && _isReady) _retryLater();
  }

  /// ホームに居続けると次の機会が来ないので、時間でもやり直す。
  void _retryLater() {
    _failures++;
    _retry = Timer(
      adsRetryDelay(_failures),
      () => unawaited(_prepareWhileReady()),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
