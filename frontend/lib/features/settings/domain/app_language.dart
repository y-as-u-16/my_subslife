/// 画面の言語の選び方。
enum AppLanguage {
  /// 端末の設定に従う。
  system('system'),
  japanese('ja'),
  english('en');

  const AppLanguage(this.value);

  /// 保存に使う値。既存の設定を読むため変えられない。
  final String value;
}
