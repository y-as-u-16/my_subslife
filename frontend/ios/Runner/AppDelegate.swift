import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    registerAppDistributionChannel(messenger: engineBridge.applicationRegistrar.messenger())
  }

  private func registerAppDistributionChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "subslife/app_distribution",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "receiptFileName" else {
        result(FlutterMethodNotImplemented)
        return
      }
      // appStoreReceiptURL は別プロセスへの問い合わせで数秒止まることがあるため、画面のスレッドでは読まない。
      // https://github.com/firebase/firebase-ios-sdk/issues/16726
      DispatchQueue.global(qos: .userInitiated).async {
        let name = Bundle.main.appStoreReceiptURL?.lastPathComponent
        DispatchQueue.main.async { result(name) }
      }
    }
  }
}
