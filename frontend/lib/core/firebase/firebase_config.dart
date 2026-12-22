import 'package:firebase_core/firebase_core.dart';
import 'package:subslife/firebase_options.dart';

/// Firebase設定クラス
class FirebaseConfig {
  static FirebaseOptions get currentPlatform {
    // firebase_options.dart から設定を取得
    return DefaultFirebaseOptions.currentPlatform;
  }
}
