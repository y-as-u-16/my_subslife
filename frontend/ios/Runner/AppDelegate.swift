import AppTrackingTransparency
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
    let messenger = engineBridge.applicationRegistrar.messenger()
    registerAppDistributionChannel(messenger: messenger)
    registerTrackingPermissionChannel(messenger: messenger)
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

  private func registerTrackingPermissionChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "subslife/tracking_permission",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "state":
        // IABTCF_ で始まるのは、同意の SDK が結果を書き込む業界共通（IAB TCF v2）のキー。
        result([
          "isNotDetermined": ATTrackingManager.trackingAuthorizationStatus == .notDetermined,
          "gdprApplies": UserDefaults.standard.object(forKey: "IABTCF_gdprApplies") as? Int,
          "purposeConsents": UserDefaults.standard.string(forKey: "IABTCF_PurposeConsents"),
        ] as [String: Any?])
      case "request":
        ATTrackingManager.requestTrackingAuthorization { _ in
          DispatchQueue.main.async { result(nil) }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
