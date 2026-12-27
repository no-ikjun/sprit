import ActivityKit
import Flutter
import WidgetKit

final class ReadingWidgetsBridge: NSObject, FlutterPlugin {
  private static let checkpoint = "sprit.readingCheckpoint"
  private static let owner = "sprit.readingSummaryOwner"
  private var pending: Task<Void, Never>?

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "sprit/reading-widgets", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(ReadingWidgetsBridge(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard #available(iOS 16.1, *) else { return result(nil) }
    // A slow ActivityKit update must not overtake a pause, finish or logout.
    let previous = pending
    pending = Task { @MainActor in
      await previous?.value
      let args = call.arguments as? [String: Any] ?? [:]
      let id = args["id"] as? String
      let defaults = UserDefaults.standard
      switch call.method {
      case "account":
        let owner = args["owner"] as? String
        if owner == nil || defaults.string(forKey: Self.owner) != owner {
          defaults.set(owner, forKey: Self.owner)
          Self.saveSummary([:])
          await Self.end(nil)
        }
      case "summary":
        if let values = args["days"] as? [String: Int] { Self.saveSummary(values) }
      case "restore":
        if let saved = defaults.dictionary(forKey: Self.checkpoint),
           saved["id"] as? String == id, let start = saved["start"] as? Date {
          let paused = saved["paused"] as? Int
          return result(["elapsed": paused ?? max(0, Int(-start.timeIntervalSinceNow)),
                         "paused": paused != nil] as [String: Any])
        }
      case "sync":
        if let id, !id.isEmpty, let seconds = args["elapsed"] as? Int,
           let running = args["running"] as? Bool {
          let start = Date().addingTimeInterval(-Double(seconds))
          var saved: [String: Any] = ["id": id, "start": start]
          if !running { saved["paused"] = seconds }
          defaults.set(saved, forKey: Self.checkpoint)
          let state = ReadingAttributes.ContentState(start: start, pausedSeconds: running ? nil : seconds)
          do {
            try await Self.sync(id, state, args)
          } catch {
            return result(FlutterError(code: "live_activity", message: error.localizedDescription, details: nil))
          }
        }
      case "end":
        await Self.end(id)
      default:
        return result(FlutterMethodNotImplemented)
      }
      result(nil)
    }
  }

  private static func saveSummary(_ days: [String: Int]) {
    guard days != ReadingSummary.totals else { return }
    ReadingSummary.totals = days
    WidgetCenter.shared.reloadTimelines(ofKind: ReadingSummary.kind)
  }
}

@available(iOS 16.1, *)
private extension ReadingWidgetsBridge {
  typealias Live = Activity<ReadingAttributes>

  static func end(_ id: String?) async {
    let defaults = UserDefaults.standard
    if id == nil || defaults.dictionary(forKey: checkpoint)?["id"] as? String == id {
      defaults.removeObject(forKey: checkpoint)
    }
    for activity in Live.activities where id == nil || activity.attributes.recordID == id {
      await dismiss(activity)
    }
  }

  static func dismiss(_ activity: Live) async {
    if #available(iOS 16.2, *) {
      await activity.end(nil, dismissalPolicy: .immediate)
    } else {
      await activity.end(using: nil, dismissalPolicy: .immediate)
    }
  }

  @MainActor static func sync(_ id: String, _ state: ReadingAttributes.ContentState,
                              _ args: [String: Any]) async throws {
    guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
    let activities = Live.activities
    for activity in activities where activity.attributes.recordID != id {
      await dismiss(activity)
    }
    if let activity = activities.first(where: { $0.attributes.recordID == id }) {
      if #available(iOS 16.2, *) {
        await activity.update(ActivityContent(state: state, staleDate: nil))
      } else {
        await activity.update(using: state)
      }
      return
    }
    let title = args["title"] as? String ?? ""
    let attributes = ReadingAttributes(
      recordID: id, title: title.isEmpty ? "독서 기록" : String(title.prefix(100)),
      goalMinutes: args["minutes"] as? Int, goalPages: args["pages"] as? Int,
      firstPage: args["firstPage"] as? Int ?? 0)
    if #available(iOS 16.2, *) {
      _ = try Live.request(attributes: attributes, content: ActivityContent(state: state, staleDate: nil))
    } else {
      _ = try Live.request(attributes: attributes, contentState: state)
    }
  }
}
