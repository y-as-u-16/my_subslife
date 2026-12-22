import 'dart:async';

import 'package:flutter/foundation.dart';

/// 画面を閉じたあとに終わった保存処理からの通知を無視し、購読を自動で止める。
abstract class ViewModel extends ChangeNotifier {
  final List<StreamSubscription<void>> _subscriptions = [];
  bool _isDisposed = false;

  @protected
  void listenTo(Stream<void> changes) {
    _subscriptions.add(changes.listen((_) => notifyListeners()));
  }

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }
}
