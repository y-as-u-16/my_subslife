import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subslife/features/settings/data/language_repository_impl.dart';
import 'package:subslife/features/settings/domain/app_language.dart';

import '../../../support/failing_preferences.dart';

void main() {
  late LanguageRepositoryImpl repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = LanguageRepositoryImpl();
  });

  test('まだ選んでいなければ、端末の設定に従う', () async {
    await repository.load();

    expect(repository.language, AppLanguage.system);
  });

  for (final (value, language) in [
    ('system', AppLanguage.system),
    ('ja', AppLanguage.japanese),
    ('en', AppLanguage.english),
    ('fr', AppLanguage.system),
    ('', AppLanguage.system),
  ]) {
    test('保存した値が「$value」なら、${language.name} になる', () async {
      SharedPreferences.setMockInitialValues({'app_language': value});

      await repository.load();

      expect(repository.language, language);
    });
  }

  test('文字列でない値が入っていても、端末の設定に従う', () async {
    SharedPreferences.setMockInitialValues({'app_language': 1});

    await repository.load();

    expect(repository.language, AppLanguage.system);
  });

  test('選んだ言語を保存し、変わったことを知らせる', () async {
    var notifications = 0;
    repository.changes.listen((_) => notifications++);

    await repository.setLanguage(AppLanguage.english);

    final reopened = LanguageRepositoryImpl();
    await reopened.load();
    expect(repository.language, AppLanguage.english);
    expect(reopened.language, AppLanguage.english);
    expect(notifications, 1);
  });

  test('読み込みに失敗しても、端末の設定に従って使い続けられる', () async {
    FailingPreferences.install();

    await repository.load();

    expect(repository.language, AppLanguage.system);
  });

  for (final (name, breakStore)
      in <(String, void Function(FailingPreferences))>[
        ('例外が出る', (store) => store.isFailing = true),
        ('端末が断る', (store) => store.isRejecting = true),
      ]) {
    test('保存で$nameと言語は変わらず、直ったあとはやり直せる', () async {
      final store = FailingPreferences.install()..isFailing = false;
      await repository.load();
      breakStore(store);

      await expectLater(
        repository.setLanguage(AppLanguage.english),
        throwsException,
      );
      expect(repository.language, AppLanguage.system);

      store
        ..isFailing = false
        ..isRejecting = false;
      await repository.setLanguage(AppLanguage.english);
      expect(repository.language, AppLanguage.english);
    });
  }
}
