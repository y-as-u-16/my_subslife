import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum AppDistribution { testFlight, appStore, unknown }

@visibleForTesting
const appDistributionChannel = MethodChannel('subslife/app_distribution');

/// 起動中の iOS アプリの配布元を、レシートのファイル名から見分ける。
///
/// StoreKit の `AppTransaction` は、レシートが無いとサインインの画面を出すことがある
/// ため使わない。調べられなかったときは [AppDistribution.unknown]。
Future<AppDistribution> readAppDistribution() async {
  try {
    final name = await appDistributionChannel.invokeMethod<String>(
      'receiptFileName',
    );
    return switch (name) {
      'sandboxReceipt' => AppDistribution.testFlight,
      'receipt' => AppDistribution.appStore,
      _ => AppDistribution.unknown,
    };
  } on PlatformException catch (error) {
    debugPrint('配布元を調べられませんでした: $error');
  } on MissingPluginException catch (error) {
    debugPrint('配布元を調べられませんでした: $error');
  }
  return AppDistribution.unknown;
}
