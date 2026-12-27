import ActivityKit
import Foundation

@available(iOS 16.1, *)
struct ReadingAttributes: ActivityAttributes {
  let recordID: String
  let title: String
  let goalMinutes: Int?
  let goalPages: Int?
  let firstPage: Int

  struct ContentState: Codable, Hashable {
    // Effective start excludes all of the user's breaks.
    let start: Date
    let pausedSeconds: Int?
  }
}

enum ReadingSummary {
  static let kind = "SpritReadingSummary"
  static let suite = "group.com.ikjunchoi.sprit"
  static let key = "readingSecondsByDay"

  static var totals: [String: Int] {
    get { UserDefaults(suiteName: suite)?.dictionary(forKey: key) as? [String: Int] ?? [:] }
    set { UserDefaults(suiteName: suite)?.set(newValue, forKey: key) }
  }

  // Use local calendar dates so a midnight rollover never moves yesterday's minutes to today.
  static func week(at date: Date, totals: [String: Int]) -> (today: Int, seconds: [Int]) {
    let calendar = Calendar(identifier: .gregorian)
    let today = calendar.component(.weekday, from: date) - 1
    let values = (0..<7).map { index -> Int in
      guard index <= today, let day = calendar.date(byAdding: .day, value: index - today, to: date)
      else { return 0 }
      let parts = calendar.dateComponents([.year, .month, .day], from: day)
      let key = String(format: "%04d-%02d-%02d", parts.year!, parts.month!, parts.day!)
      return max(0, totals[key] ?? 0)
    }
    return (today, values)
  }
}
