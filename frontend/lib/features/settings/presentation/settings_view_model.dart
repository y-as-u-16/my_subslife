import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/features/settings/domain/cloud_sync_repository.dart';

class SettingsViewModel extends ViewModel {
  SettingsViewModel({required CloudSyncRepository repository})
    : _repository = repository,
      _isCloudSyncEnabled = repository.isEnabled;

  final CloudSyncRepository _repository;

  // 有効化に失敗しても保存済みの設定は変わるため、画面の表示は別に持つ。
  bool _isCloudSyncEnabled;
  bool _isBusy = false;

  bool get isCloudSyncEnabled => _isCloudSyncEnabled;

  bool get isSyncAvailable => _repository.isSyncAvailable;

  bool get isBusy => _isBusy;

  Future<void> setCloudSyncEnabled(bool isEnabled) => _runBusy(() async {
    await _repository.setEnabled(isEnabled: isEnabled);
    _isCloudSyncEnabled = isEnabled;
  });

  Future<void> syncNow() => _runBusy(_repository.syncNow);

  Future<void> _runBusy(Future<void> Function() action) async {
    _setBusy(true);
    try {
      await action();
    } finally {
      _setBusy(false);
    }
  }

  void _setBusy(bool isBusy) {
    _isBusy = isBusy;
    notifyListeners();
  }
}
