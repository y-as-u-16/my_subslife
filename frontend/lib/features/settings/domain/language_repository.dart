import 'package:subslife/features/settings/domain/app_language.dart';

/// 選んだ言語の正本。
abstract interface class LanguageRepository {
  AppLanguage get language;

  Stream<void> get changes;

  /// 読み込めないときや、知らない値のときは、端末の設定に従う。
  Future<void> load();

  /// 保存できたときだけ [language] を変える。失敗には [Exception] を投げる。
  Future<void> setLanguage(AppLanguage language);
}
