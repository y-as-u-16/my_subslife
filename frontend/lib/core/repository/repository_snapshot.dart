enum RepositoryOperation { load, add, update, delete }

/// 最後に失敗した操作とその原因。画面に出す文言は ViewModel が決める。
class RepositoryFailure {
  const RepositoryFailure(this.operation, this.cause);

  final RepositoryOperation operation;
  final Object cause;
}

/// Repository が持つ正本の、ある時点の状態。
class RepositorySnapshot<T> {
  RepositorySnapshot({
    Iterable<T> items = const [],
    this.isLoading = false,
    this.failure,
  }) : items = List.unmodifiable(items);

  final List<T> items;
  final bool isLoading;
  final RepositoryFailure? failure;

  bool get isLoadFailed => failure?.operation == RepositoryOperation.load;
}
