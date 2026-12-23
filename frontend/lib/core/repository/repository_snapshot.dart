/// Repository が持つ正本の、ある時点の状態。
class RepositorySnapshot<T> {
  RepositorySnapshot({
    Iterable<T> items = const [],
    this.isLoading = false,
    this.isLoadFailed = false,
  }) : items = List.unmodifiable(items);

  final List<T> items;
  final bool isLoading;

  /// 最後の読み込みに失敗したまま。[items] が端末の中身とそろっていないことがある。
  final bool isLoadFailed;
}
