import Flutter
import SwiftUI
import UIKit

typealias Properties = [String: Any]

final class SpritControlFactory: NSObject, FlutterPlatformViewFactory {
  private let registrar: FlutterPluginRegistrar
  private let messenger: FlutterBinaryMessenger

  init(_ registrar: FlutterPluginRegistrar) {
    self.registrar = registrar
    messenger = registrar.messenger()
    super.init()
    registrar.register(self, withId: "sprit/controls")
    let library = FlutterMethodChannel(name: "sprit/library", binaryMessenger: messenger)
    library.setMethodCallHandler { call, result in
      guard let kind = SpritLibrarySheet.Kind(rawValue: call.method),
            let values = call.arguments as? Properties else { result(FlutterMethodNotImplemented); return }
      guard let presenter = registrar.viewController, presenter.viewIfLoaded?.window != nil,
            presenter.presentedViewController == nil else { result(false); return }
      presenter.view.endEditing(true)
      let sheet = SpritLibrarySheet(kind: kind, values: values, channel: library) { result($0) }
      presenter.present(sheet, animated: true)
    }
    let picker = FlutterMethodChannel(name: "sprit/picker", binaryMessenger: messenger)
    picker.setMethodCallHandler { call, result in
      guard call.method == "present", let properties = call.arguments as? Properties else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let presenter = registrar.viewController, presenter.viewIfLoaded?.window != nil,
            presenter.presentedViewController == nil else { result(nil); return }
      presenter.view.endEditing(true)
      let sheet = SpritPickerSheet(properties: properties) { result($0) }
      presenter.present(sheet, animated: true)
    }
    let alerts = FlutterMethodChannel(name: "sprit/alerts", binaryMessenger: messenger)
    alerts.setMethodCallHandler { call, result in
      guard ["present", "nickname"].contains(call.method), let values = call.arguments as? Properties else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let presenter = registrar.viewController, presenter.viewIfLoaded?.window != nil,
            presenter.presentedViewController == nil else { result(nil); return }
      if call.method == "nickname" {
        let original = values["nickname"] as? String ?? ""
        let dialog = UIAlertController(title: "닉네임 변경", message: "닉네임은 2~8자로 입력해 주세요.", preferredStyle: .alert)
        dialog.addAction(UIAlertAction(title: "취소", style: .cancel) { _ in result(nil) })
        let submit = UIAlertAction(title: "변경", style: .default) { [weak dialog] _ in
          result(dialog?.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines))
        }
        submit.isEnabled = false
        dialog.addAction(submit)
        dialog.preferredAction = submit
        dialog.addTextField { [weak submit] field in
          field.text = original
          field.placeholder = "닉네임"
          field.clearButtonMode = .whileEditing
          field.autocorrectionType = .no
          field.addAction(UIAction { [weak field, submit] _ in
            let name = field?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            submit?.isEnabled = (2...8).contains(name.count) && name != original
          }, for: .editingChanged)
        }
        presenter.present(dialog, animated: true)
        return
      }
      let alert = UIAlertController(title: values["title"] as? String, message: values["message"] as? String,
                                    preferredStyle: .alert)
      alert.addAction(UIAlertAction(title: values["confirm"] as? String, style: .default) { _ in result(true) })
      presenter.present(alert, animated: true)
    }
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier id: Int64, arguments args: Any?) -> FlutterPlatformView {
    SpritControl(frame: frame, id: id, messenger: messenger, presenter: registrar.viewController, properties: args as? Properties ?? [:])
  }
}

extension UIColor {
  convenience init(argb: NSNumber) {
    let value = argb.uint32Value
    self.init(red: CGFloat((value >> 16) & 255) / 255, green: CGFloat((value >> 8) & 255) / 255,
              blue: CGFloat(value & 255) / 255, alpha: CGFloat(value >> 24) / 255)
  }
}

final class SpritControl: NSObject, FlutterPlatformView {
  private let host: UIView
  let channel: FlutterMethodChannel
  private var hostingController: UIViewController?
  var update: ((Properties) -> Void)?

  init(frame: CGRect, id: Int64, messenger: FlutterBinaryMessenger, presenter: UIViewController?, properties: Properties) {
    host = UIView(frame: frame)
    channel = FlutterMethodChannel(name: "sprit/controls/\(id)", binaryMessenger: messenger)
    super.init()
    // All SPRIT screens currently have fixed light backgrounds.
    host.overrideUserInterfaceStyle = .light
    if let tint = properties["tint"] as? NSNumber { host.tintColor = UIColor(argb: tint) }
    switch properties["kind"] as? String {
    case "transitionBackdrop":
      // Compositing boundary only. The route itself paints its background.
      host.backgroundColor = .clear
      host.isUserInteractionEnabled = false
      host.accessibilityElementsHidden = true
    case "tabs": installTabs(properties, parent: presenter)
    case "navigation": installNavigation(properties)
    case "scrollEdge":
      host.isUserInteractionEnabled = false
      host.accessibilityElementsHidden = true
      let canvas = (properties["canvas"] as? NSNumber).map(UIColor.init(argb:)) ?? .systemBackground
      let fadeHeight = (properties["fadeHeight"] as? NSNumber).map { CGFloat($0.doubleValue) }
      let edge = SpritScrollEdge(canvas: canvas, fadeHeight: fadeHeight)
      embed(edge)
      // Even an empty material tints the canvas. Hide both blur and gradient at the top.
      update = { values in edge.isHidden = values["scrolledUnder"] as? Bool != true }
    case "button": installButton(properties)
    case "segments": installSegments(properties)
    case "switch": installSwitch(properties)
    case "slider": installSlider()
    case "spinner": installSpinner(properties)
    case "menu": installMenu(properties)
    case "input": installInput(properties)
    case "hours": installHours(properties)
    case "rating": installRating()
    default: assertionFailure("Unregistered SPRIT control")
    }
    update?(properties)
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "update":
        let values = call.arguments as? Properties ?? [:]
        if let tint = values["tint"] as? NSNumber { self?.host.tintColor = UIColor(argb: tint) }
        self?.update?(values)
      case "blur": self?.host.endEditing(true)
      default: result(FlutterMethodNotImplemented); return
      }
      result(nil)
    }
  }

  func view() -> UIView { host }

  deinit {
    channel.setMethodCallHandler(nil)
    hostingController?.willMove(toParent: nil)
    hostingController?.view.removeFromSuperview()
    hostingController?.removeFromParent()
  }

  func send(_ event: String, _ value: Any? = nil) {
    channel.invokeMethod(event, arguments: value)
  }

  func hostSwiftUI<Content: View>(_ content: Content, parent: UIViewController?) {
    let controller = UIHostingController(rootView: content)
    // Flutter already accounts for the safe area when sizing the platform view.
    if #available(iOS 16.4, *) { controller.safeAreaRegions = [] }
    hostingController = controller
    parent?.addChild(controller)
    controller.view.backgroundColor = .clear
    embed(controller.view)
    if let parent { controller.didMove(toParent: parent) }
  }

  func embed(_ child: UIView, fill: Bool = true) {
    host.addSubview(child)
    child.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      child.centerXAnchor.constraint(equalTo: host.centerXAnchor),
      child.centerYAnchor.constraint(equalTo: host.centerYAnchor),
    ])
    if fill {
      NSLayoutConstraint.activate([
        child.widthAnchor.constraint(equalTo: host.widthAnchor),
        child.heightAnchor.constraint(equalTo: host.heightAnchor),
      ])
    }
  }
}
