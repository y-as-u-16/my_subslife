import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/repository/repository_snapshot.dart';
import 'package:subslife/core/repository/snapshot_store.dart';

void main() {
  late SnapshotStore<int> store;
  late List<RepositorySnapshot<int>> emitted;

  setUp(() {
    store = SnapshotStore<int>();
    emitted = [];
    store.changes.listen(emitted.add);
  });

  tearDown(() => store.dispose());

  Future<void> loadItems(List<int> items) => store.load(() async => items);

  test('読み込み中を伝えてから、結果を伝える', () async {
    await loadItems([1, 2]);

    expect(emitted.map((snapshot) => snapshot.isLoading), [true, false]);
    expect(store.current.items, [1, 2]);
    expect(store.current.failure, isNull);
  });

  test('読み込みに失敗すると、前の内容を残して失敗を伝える', () async {
    await loadItems([1]);
    final cause = StateError('壊れた行');

    await store.load(() async => throw cause);

    expect(store.current.items, [1]);
    expect(store.current.isLoading, isFalse);
    expect(store.current.failure?.operation, RepositoryOperation.load);
    expect(store.current.failure?.cause, cause);
  });

  test('失敗のあとに読み直せると、失敗は消える', () async {
    await store.load(() async => throw Exception('一時的な失敗'));

    await loadItems([1]);

    expect(store.current.failure, isNull);
    expect(store.current.items, [1]);
  });

  test('保存できてから正本を変える', () async {
    await loadItems([1]);
    List<int>? itemsWhileSaving;

    await store.write(
      RepositoryOperation.add,
      save: () async => itemsWhileSaving = store.current.items,
      apply: (items) => [...items, 2],
    );

    expect(itemsWhileSaving, [1]);
    expect(store.current.items, [1, 2]);
  });

  test('保存に失敗すると、正本を変えずに例外を投げ直す', () async {
    await loadItems([1]);

    await expectLater(
      store.write(
        RepositoryOperation.delete,
        save: () async => throw Exception('保存できない'),
        apply: (_) => [],
      ),
      throwsException,
    );

    expect(store.current.items, [1]);
    expect(store.current.failure?.operation, RepositoryOperation.delete);

    store.clearFailure();
    expect(store.current.failure, isNull);
  });

  test('外から正本を書き換えられない', () async {
    await loadItems([1]);
    expect(() => store.current.items.add(2), throwsUnsupportedError);
  });
}
