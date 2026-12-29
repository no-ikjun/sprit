import SwiftUI
import WidgetKit

private struct ReadingEntry: TimelineEntry {
  let date: Date
  let today: Int
  let seconds: [Int]

  static let preview = ReadingEntry(date: .now, today: 6, seconds: [18,42,0,19,0,25,32].map { $0 * 60 })

  static func entry(at date: Date, totals: [String: Int]) -> ReadingEntry {
    let week = ReadingSummary.week(at: date, totals: totals)
    return ReadingEntry(date: date, today: week.today, seconds: week.seconds)
  }
}

private struct ReadingProvider: TimelineProvider {
  func placeholder(in context: Context) -> ReadingEntry { .preview }

  func getSnapshot(in context: Context, completion: @escaping (ReadingEntry) -> Void) {
    completion(context.isPreview ? .preview : .entry(at: .now, totals: ReadingSummary.totals))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<ReadingEntry>) -> Void) {
    let now = Date()
    let totals = ReadingSummary.totals
    let calendar = Calendar.current
    let midnight = calendar.startOfDay(for: now)
    // Precompute day changes even when the user doesn't launch SPRIT for a week.
    let dates = [now] + (1...7).compactMap { calendar.date(byAdding: .day, value: $0, to: midnight) }
    completion(Timeline(entries: dates.map { .entry(at: $0, totals: totals) }, policy: .atEnd))
  }
}

private struct SummaryView: View {
  @Environment(\.widgetFamily) private var family
  @Environment(\.colorScheme) private var scheme
  let entry: ReadingEntry
  private var accent: Color { scheme == .dark ? .spritMint : Color(red: 0, green: 99/255, blue: 110/255) }
  private var total: Int { entry.seconds.reduce(0, +) }

  private func duration(_ seconds: Int) -> String {
    if seconds > 0 && seconds < 60 { return "\(seconds)초" }
    let minutes = seconds / 60
    if minutes < 60 { return "\(minutes)분" }
    return "\(minutes / 60)시간" + (minutes % 60 == 0 ? "" : " \(minutes % 60)분")
  }

  private var heading: some View {
    VStack(alignment: .leading, spacing: 4) {
      HStack(spacing: 6) {
        BookMark().frame(width: 15, height: 17)
        Text("오늘의 독서").font(.sprit(13, bold: true))
      }.foregroundStyle(accent).widgetAccentable()
      Text(duration(entry.seconds[entry.today])).font(.sprit(29, bold: true))
    }
  }

  @ViewBuilder private var chart: some View {
    if total == 0 {
      Text("첫 기록을\n남겨보세요").font(.sprit(14)).foregroundStyle(.secondary).lineLimit(2)
    } else {
      let peak = max(1, entry.seconds.max() ?? 0)
      let labels = ["일","월","화","수","목","금","토"]
      HStack(alignment: .bottom, spacing: 2) {
        ForEach(0..<7, id: \.self) { day in
          let value = entry.seconds[day]
          let current = day == entry.today
          let tint = current ? Color(red: 0, green: 127/255, blue: 140/255) : .spritMint
          VStack(spacing: 4) {
            GeometryReader { box in
              Capsule()
                .fill(value == 0 ? Color.secondary.opacity(0.18) : tint)
                .frame(width: min(10, box.size.width),
                       height: max(4, box.size.height * CGFloat(value) / CGFloat(peak)))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
            Text(labels[day]).font(.sprit(11, bold: current))
              .foregroundStyle(current ? accent : .secondary)
          }
          .accessibilityElement(children: .ignore)
          .accessibilityLabel("\(labels[day])요일 \(duration(value))")
        }
      }
    }
  }

  private var content: some View {
    HStack(spacing: 14) {
      VStack(alignment: .leading, spacing: 6) {
        heading
        Spacer(minLength: 0)
        if family == .systemSmall {
          chart
        } else {
          Text("이번 주  \(entry.seconds.filter { $0 > 0 }.count)일")
            .font(.sprit(12)).foregroundStyle(.secondary)
          Text(duration(total)).font(.sprit(16, bold: true))
        }
      }
      .frame(maxWidth: family == .systemSmall ? .infinity : 116, alignment: .leading)
      if family == .systemMedium {
        chart.frame(maxWidth: .infinity).padding(.vertical, 6)
      }
    }
    .lineLimit(1).minimumScaleFactor(0.62)
  }

  var body: some View {
    if #available(iOSApplicationExtension 17.0, *) {
      content.containerBackground(for: .widget) { Color(uiColor: .systemBackground) }
    } else {
      content.padding(16).background(Color(uiColor: .systemBackground))
    }
  }
}

struct ReadingSummaryWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: ReadingSummary.kind, provider: ReadingProvider()) { entry in
      SummaryView(entry: entry)
    }
    .configurationDisplayName("오늘의 독서")
    .description("오늘과 이번 주에 저장한 독서 시간을 확인해요.")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}
