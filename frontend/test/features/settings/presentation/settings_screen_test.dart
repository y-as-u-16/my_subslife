import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:subslife/features/settings/domain/cloud_sync_repository.dart';
import 'package:subslife/features/settings/presentation/settings_screen.dart';

import '../../../support/fake_repositories.dart';

void main() {
  late FakeCloudSyncRepository repository;

  Future<void> open(WidgetTester tester) => tester.pumpWidget(
    Provider<CloudSyncRepository>.value(
      value: repository,
      child: const MaterialApp(home: SettingsScreen()),
    ),
  );

  setUp(() => repository = FakeCloudSyncRepository());

  testWidgets('有効にすると、手動で同期できる', (tester) async {
    await open(tester);
    expect(find.text('オフライン'), findsOneWidget);
    expect(find.text('今すぐ同期'), findsNothing);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('クラウド同期が有効になりました'), findsOneWidget);
    expect(find.text('クラウド同期利用可能'), findsOneWidget);

    await tester.tap(find.text('今すぐ同期'));
    await tester.pumpAndSettle();
    expect(repository.syncCount, 1);
  });

  testWidgets('有効化に失敗すると理由を示し、無効のまま残る', (tester) async {
    repository.error = '圏外';
    await open(tester);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(find.textContaining('設定の変更に失敗しました: '), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
  });
}
