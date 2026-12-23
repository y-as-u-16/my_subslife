import 'dart:async';
import 'dart:developer';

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

  /// 失敗しても例外は投げず、[RepositorySnapshot.isLoadFailed] で伝える。
  Future<void> load(Future<List<T>> Function() fetch) async {
    _emit(isLoading: true);
    try {
      _emit(items: await fetch(), isLoading: false, isLoadFailed: false);
    } on Object catch (error, stackTrace) {
      // 壊れた行の型変換エラー（Error）も、読み込みの失敗として画面に出す。
      _log('読み込みに失敗しました', error, stackTrace);
      _emit(isLoading: false, isLoadFailed: true);
    }
  }

  /// 保存できたときだけ正本を変える。失敗は呼び出し元へ投げ直す。
  Future<void> write({
    required Future<void> Function() save,
    required Iterable<T> Function(List<T> items) apply,
  }) async {
    try {
      await save();
    } on Object catch (error, stackTrace) {
      _log('保存に失敗しました', error, stackTrace);
      rethrow;
    }
    _emit(items: apply(_current.items));
  }

  Future<void> dispose() => _controller.close();

  void _log(String message, Object error, StackTrace stackTrace) => log(
    '$T の$message',
    name: 'repository',
    error: error,
    stackTrace: stackTrace,
  );

  void _emit({Iterable<T>? items, bool? isLoading, bool? isLoadFailed}) {
    _current = RepositorySnapshot(
      items: items ?? _current.items,
      isLoading: isLoading ?? _current.isLoading,
      isLoadFailed: isLoadFailed ?? _current.isLoadFailed,
    );
    _controller.add(_current);
  }
}
