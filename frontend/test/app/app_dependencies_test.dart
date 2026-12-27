import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subslife/app/app_dependencies.dart';
import 'package:subslife/core/database/app_database.dart';
import 'package:subslife/features/settings/domain/app_language.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('準備が終わった時点で、選んだ言語を読み終えている', () async {
    SharedPreferences.setMockInitialValues({'app_language': 'en'});

    final dependencies = await AppDependencies.prepare(database: AppDatabase());

    expect(dependencies.language.language, AppLanguage.english);
  });
}
