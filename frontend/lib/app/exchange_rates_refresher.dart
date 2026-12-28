import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/time/day_changes.dart';
import 'package:subslife/features/currency/domain/currency_repository.dart';
import 'package:subslife/features/subscription/domain/subscription_repository.dart';

/// 合計とは違う通貨のサブスクがあるときだけ、為替レートを新しくする。
///
/// 換算が要らない人の端末からは、通信しない。
class ExchangeRatesRefresher extends StatefulWidget {
  const ExchangeRatesRefresher({required this.child, super.key});

  final Widget child;

  @override
  State<ExchangeRatesRefresher> createState() => _ExchangeRatesRefresherState();
}

class _ExchangeRatesRefresherState extends State<ExchangeRatesRefresher> {
  late final SubscriptionRepository _subscriptions = context.read();
  late final CurrencyRepository _currency = context.read();
  late final AppLifecycleListener _lifecycle;
  late final List<StreamSubscription<void>> _changes;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    _changes = [
      _subscriptions.changes.listen((_) => _refresh()),
      _currency.changes.listen((_) => _refresh()),
      context.read<DayChanges>().stream.listen((_) => _refresh()),
    ];
  }

  @override
  void dispose() {
    for (final change in _changes) {
      unawaited(change.cancel());
    }
    _lifecycle.dispose();
    super.dispose();
  }

  void _refresh() {
    final needsConversion = _subscriptions.snapshot.items.any(
      (item) => item.currency != _currency.totalCurrency,
    );
    if (needsConversion) unawaited(_currency.refreshRates());
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
