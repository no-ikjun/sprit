import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?
  ) -> UIInterfaceOrientationMask {
    if #available(iOS 27.0, *), let scene = window?.windowScene,
       let delegate = scene.delegate as? SpritSceneDelegate {
      return delegate.supportedInterfaceOrientations(for: scene)
    }
    return UIDevice.current.userInterfaceIdiom == .pad ? .all : .portrait
  }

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
      FlutterEventChannel(name: "sprit/windowLayout", binaryMessenger: registrar.messenger())
        .setStreamHandler(WindowLayoutProbe(registrar: registrar))
      let environment = FlutterMethodChannel(name: "sprit/environment", binaryMessenger: registrar.messenger())
      environment.setMethodCallHandler { call, result in
        switch call.method {
        case "isSimulator":
          #if targetEnvironment(simulator)
            result(true)
          #else
            result(false)
          #endif
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }
}

// iOS 27 queries the scene before Flutter has subscribed to window layout.
// Remember a foldable even when rotating hides the vertical bar and division.
final class SpritSceneDelegate: FlutterSceneDelegate {
  private var hasHinge = false

  @available(iOS 27.0, *)
  override func supportedInterfaceOrientations(for windowScene: UIWindowScene) -> UIInterfaceOrientationMask {
    let traits = windowScene.traitCollection
    if traits.userInterfaceIdiom == .pad { return .all }
    if #available(iOS 27.1, *), traits.userInterfaceIdiom == .phone,
       hasHinge || traits.verticalBarEdge != .unspecified ||
       (traits.horizontalSizeClass == .regular && traits.verticalSizeClass == .regular) {
      return .allButUpsideDown
    }
    return .portrait
  }

  @available(iOS 27.1, *)
  func foundHinge(in window: UIWindow) {
    guard !hasHinge else { return }
    hasHinge = true
    window.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
  }
}

// Flutter exposes safe area insets but not UIKit's bar guide or fold.
// Observe them on a transparent, non-interactive view in Flutter coordinates.
private final class WindowLayoutProbe: UIView, FlutterStreamHandler {
  private weak var registrar: FlutterPluginRegistrar?
  private var sink: FlutterEventSink?
  private var last: NSDictionary?

  init(registrar: FlutterPluginRegistrar) {
    self.registrar = registrar
    super.init(frame: .zero)
    isUserInteractionEnabled = false
    autoresizingMask = [.flexibleWidth, .flexibleHeight]
    if #available(iOS 27.1, *) {
      // Detect the hardware once. The vertical bar can disappear on rotation.
      addInteraction(UIHingeInteraction { [weak self] interaction, update in
        guard update.hinge != nil, let window = self?.window,
              let delegate = window.windowScene?.delegate as? SpritSceneDelegate else { return }
        delegate.foundHinge(in: window)
        interaction.isEnabled = false
      })
      registerForTraitChanges(UITraitCollection.systemTraitsAffectingVerticalBarEdge) {
        (view: WindowLayoutProbe, _) in view.setNeedsLayout()
      }
    }
  }

  required init?(coder: NSCoder) { fatalError() }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    guard let root = registrar?.viewController?.view else {
      events(FlutterEndOfEventStream)
      return nil
    }
    sink = events
    frame = root.bounds
    root.addSubview(self)
    setNeedsLayout()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    last = nil
    removeFromSuperview()
    return nil
  }

  override func didMoveToWindow() {
    super.didMoveToWindow()
    setNeedsLayout()
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    guard window != nil, !bounds.isEmpty else { return }
    let traits = traitCollection
    if traits.userInterfaceIdiom == .pad {
      publish(["width": bounds.width, "height": bounds.height,
               "regular": traits.horizontalSizeClass == .regular])
      return
    }
    guard #available(iOS 27.1, *) else { return }
    let edge: NSDirectionalRectEdge?
    switch traits.verticalBarEdge {
    case .leading: edge = .leading
    case .trailing: edge = .trailing
    default: edge = nil
    }
    let division = reservedRegions(kind: .division).first?.frame ?? .zero
    let regular = traits.horizontalSizeClass == .regular
    // Keep the existing single-column layout on standard portrait phones.
    let adaptive = traits.userInterfaceIdiom == .phone && (edge != nil || regular || !division.isEmpty)
    var data: [String: Any] = [:]
    if adaptive {
      data["width"] = bounds.width
      data["height"] = bounds.height
      data["regular"] = regular
      if let edge {
        // Flutter lays out its views by frame, without an Auto Layout pass
        // to resolve a newly created UILayoutGuide.
        let region: UIView.LayoutRegion
        if #available(iOS 27.2, *) {
          region = .bar(onEdge: edge)
        } else {
          region = .bar(onEdge: edge, extent: 64)
        }
        let bar = bounds.inset(by: edgeInsets(for: region)).intersection(bounds)
        if !bar.isEmpty { data["bar"] = [bar.minX, bar.minY, bar.width, bar.height] }
      }
      if !division.isEmpty {
        data["division"] = [division.minX, division.minY, division.width, division.height]
      }
    }
    publish(data)
  }

  private func publish(_ data: [String: Any]) {
    let current = data as NSDictionary
    if current != last {
      last = current
      sink?(data)
    }
  }
}
