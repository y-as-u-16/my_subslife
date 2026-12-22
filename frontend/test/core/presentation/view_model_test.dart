import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/presentation/view_model.dart';

class _SampleViewModel extends ViewModel {
  _SampleViewModel(Stream<void> changes) {
    listenTo(changes);
  }

  void finishWork() => notifyListeners();
}

void main() {
  late StreamController<void> changes;
  late _SampleViewModel viewModel;
  late int notifications;

  setUp(() {
    changes = StreamController<void>.broadcast(sync: true);
    notifications = 0;
    viewModel = _SampleViewModel(changes.stream)
      ..addListener(() => notifications++);
  });

  test('購読したデータが変わると画面へ伝える', () {
    changes.add(null);

    expect(notifications, 1);
  });

  test('画面を閉じると購読を止め、あとから終わった処理の通知も無視する', () {
    viewModel.dispose();

    expect(changes.hasListener, isFalse);
    expect(viewModel.finishWork, returnsNormally);
    expect(notifications, 0);
  });
}
