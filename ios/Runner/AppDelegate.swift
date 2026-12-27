import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
    DispatchQueue.main.async {
      UIApplication.shared.registerForRemoteNotifications()
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // UIScene 라이프사이클에서는 엔진이 FlutterSceneDelegate 쪽에서 생성되므로
  // 플러그인 등록도 엔진 초기화 시점에 한다.
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SpritReadingWidgets") {
      ReadingWidgetsBridge.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SpritControls") {
      _ = SpritControlFactory(registrar)
      let environment = FlutterMethodChannel(name: "sprit/environment", binaryMessenger: registrar.messenger())
      environment.setMethodCallHandler { call, result in
        guard call.method == "isSimulator" else { result(FlutterMethodNotImplemented); return }
        #if targetEnvironment(simulator)
          result(true)
        #else
          result(false)
        #endif
      }
    }
  }
}
