import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/features/settings/domain/app_language.dart';
import 'package:subslife/features/settings/domain/language_repository.dart';

/// アプリ全体の表示言語。画面ごとではなく、アプリの根元に 1 つだけ置く。
class LanguageViewModel extends ViewModel {
  LanguageViewModel({required LanguageRepository repository})
    : _repository = repository {
    listenTo(repository.changes);
  }

  final LanguageRepository _repository;

  AppLanguage get language => _repository.language;

  /// 保存できなければ、言語を変えずに例外を投げる。
  Future<void> select(AppLanguage language) =>
      _repository.setLanguage(language);
}
