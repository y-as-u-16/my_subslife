import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

/// [isFailing] の間だけ読み書きに失敗する、設定の保存先。
class FailingPreferences extends InMemorySharedPreferencesStore {
  FailingPreferences._() : super.empty();

  bool isFailing = true;

  /// 例外ではなく、false を返して断る。
  bool isRejecting = false;

  static FailingPreferences install() {
    SharedPreferences.resetStatic();
    final store = FailingPreferences._();
    SharedPreferencesStorePlatform.instance = store;
    return store;
  }

  @override
  Future<Map<String, Object>> getAllWithParameters(
    GetAllParameters parameters,
  ) async {
    if (isFailing) throw Exception('読み込めない');
    return super.getAllWithParameters(parameters);
  }

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    if (isFailing) throw Exception('書き込めない');
    if (isRejecting) return false;
    return super.setValue(valueType, key, value);
  }
}
