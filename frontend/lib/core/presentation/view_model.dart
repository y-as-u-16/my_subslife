import 'dart:async';

import 'package:flutter/foundation.dart';

/// 画面を閉じたあとに終わった保存処理からの通知を無視し、購読を自動で止める。
abstract class ViewModel extends ChangeNotifier {
  final List<StreamSubscription<void>> _subscriptions = [];
  bool _isDisposed = false;

  /// [onChange] は、画面へ伝える前に、ViewModel の中の状態を直すときに使う。
  @protected
  void listenTo(Stream<void> changes, {void Function()? onChange}) {
    _subscriptions.add(
      changes.listen((_) {
        onChange?.call();
        notifyListeners();
      }),
    );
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
