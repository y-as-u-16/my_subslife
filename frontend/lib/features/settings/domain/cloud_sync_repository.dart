/// クラウド同期の設定と実行。
abstract interface class CloudSyncRepository {
  bool get isEnabled;

  /// 同期が有効で、ログインも済んでいる。
  bool get isSyncAvailable;

  /// 保存済みの設定を読み、有効ならログインまで済ませる。
  Future<void> initialize();

  /// 有効化に失敗すると [Exception] を投げる。
  Future<void> setEnabled({required bool isEnabled});

  /// 端末のデータをクラウドへ送る。同期できない状態なら何もしない。
  Future<void> syncNow();
}
