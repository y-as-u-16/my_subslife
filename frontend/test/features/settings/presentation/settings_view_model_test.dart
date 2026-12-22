import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/features/settings/presentation/settings_view_model.dart';

import '../../../support/fake_repositories.dart';

void main() {
  late FakeCloudSyncRepository repository;
  late SettingsViewModel viewModel;

  setUp(() {
    repository = FakeCloudSyncRepository();
    viewModel = SettingsViewModel(repository: repository);
  });

  test('有効にすると表示が変わり、処理の間だけ操作を止める', () async {
    final enabling = viewModel.setCloudSyncEnabled(true);
    expect(viewModel.isBusy, isTrue);

    await enabling;

    expect(viewModel.isBusy, isFalse);
    expect(viewModel.isCloudSyncEnabled, isTrue);
    expect(viewModel.isSyncAvailable, isTrue);
  });

  test('有効化に失敗すると表示は無効のままで、直ればやり直せる', () async {
    repository.error = '圏外';

    await expectLater(viewModel.setCloudSyncEnabled(true), throwsException);
    expect(viewModel.isCloudSyncEnabled, isFalse);
    expect(viewModel.isBusy, isFalse);

    repository.error = null;
    await viewModel.setCloudSyncEnabled(true);
    expect(viewModel.isCloudSyncEnabled, isTrue);
  });

  test('手動で同期し、失敗は呼び出し元へ伝える', () async {
    await viewModel.syncNow();
    expect(repository.syncCount, 1);

    repository.error = '圏外';
    await expectLater(viewModel.syncNow(), throwsException);
    expect(viewModel.isBusy, isFalse);
  });
}
