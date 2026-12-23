import 'dart:async';

import 'package:subslife/core/repository/repository_snapshot.dart';

/// 正本を持ち、変わるたびに購読者へ伝える。Repository の実装が内部で使う。
class SnapshotStore<T> {
  // 画面は変更の直後に同じフレームで描き直す前提なので、同期で伝える。
  final _controller = StreamController<RepositorySnapshot<T>>.broadcast(
    sync: true,
  );

  RepositorySnapshot<T> _current = RepositorySnapshot();

  RepositorySnapshot<T> get current => _current;

  Stream<RepositorySnapshot<T>> get changes => _controller.stream;

  /// 失敗しても例外は投げず、[RepositorySnapshot.failure] で伝える。
  Future<void> load(Future<List<T>> Function() fetch) async {
    _emit(isLoading: true);
    try {
      _emit(items: await fetch(), isLoading: false);
    } on Object catch (cause) {
      // 壊れた行の型変換エラー（Error）も、読み込みの失敗として画面に出す。
      _emit(
        isLoading: false,
        failure: RepositoryFailure(RepositoryOperation.load, cause),
      );
    }
  }

  /// 保存できたときだけ正本を変える。失敗は記録したうえで呼び出し元へ投げ直す。
  Future<void> write(
    RepositoryOperation operation, {
    required Future<void> Function() save,
    required Iterable<T> Function(List<T> items) apply,
  }) async {
    try {
      await save();
    } on Object catch (cause) {
      _emit(failure: RepositoryFailure(operation, cause));
      rethrow;
    }
    _emit(items: apply(_current.items));
  }

  void clearFailure() => _emit();

  Future<void> dispose() => _controller.close();

  void _emit({
    Iterable<T>? items,
    bool? isLoading,
    RepositoryFailure? failure,
  }) {
    _current = RepositorySnapshot(
      items: items ?? _current.items,
      isLoading: isLoading ?? _current.isLoading,
      failure: failure,
    );
    _controller.add(_current);
  }
}
