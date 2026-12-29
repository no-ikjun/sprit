import ActivityKit
import SwiftUI
import WidgetKit

// The two strokes and dot from the 18 pt symbol in logo_opacity.svg.
private struct SpritMark: Shape {
  func path(in rect: CGRect) -> Path {
    let scale = min(rect.width, rect.height) / 18
    var strokes = Path()
    strokes.move(to: CGPoint(x: 2.59, y: 3.35))
    strokes.addLine(to: CGPoint(x: 14.66, y: 15.42))
    strokes.move(to: CGPoint(x: 12.52, y: 2.36))
    strokes.addLine(to: CGPoint(x: 15.65, y: 5.48))
    var mark = strokes.strokedPath(.init(lineWidth: 4.6, lineCap: .round))
    mark.addEllipse(in: CGRect(x: 0.09, y: 12.53, width: 5.38, height: 5.38))
    return mark.applying(CGAffineTransform(translationX: rect.midX - 9 * scale, y: rect.midY - 9 * scale)
      .scaledBy(x: scale, y: scale))
  }
}

private extension ActivityViewContext where Attributes == ReadingAttributes {
  var status: String { state.pausedSeconds == nil ? "독서 중" : "잠시 쉬는 중" }

  var goal: String {
    if let minutes = attributes.goalMinutes { return "목표 \(minutes)분" }
    guard let pages = attributes.goalPages else { return "자유 독서" }
    let start = attributes.firstPage
    return "목표 \(pages)쪽" + (start > 0 ? "  ·  \(start)쪽부터" : "")
  }

  @ViewBuilder var progress: some View {
    if let minutes = attributes.goalMinutes, minutes > 0 {
      let seconds = Double(minutes) * 60
      Group {
        if let paused = state.pausedSeconds {
          ProgressView(value: min(Double(paused) / seconds, 1))
        } else {
          ProgressView(timerInterval: state.start...state.start.addingTimeInterval(seconds),
                       countsDown: false, label: { EmptyView() }, currentValueLabel: { EmptyView() })
        }
      }
      .progressViewStyle(.linear)
      .tint(.spritMint)
    }
  }

  func clock(_ size: CGFloat, width: CGFloat) -> some View {
    Group {
      if let time = state.pausedSeconds {
        let prefix = time >= 3600 ? "\(time / 3600):" : ""
        Text(verbatim: prefix + String(format: "%02d:%02d", (time / 60) % 60, time % 60))
      } else {
        Text(timerInterval: state.start...Date.distantFuture, countsDown: false)
      }
    }
    .font(.system(size: size, weight: .semibold).monospacedDigit())
    .lineLimit(1).minimumScaleFactor(0.62)
    .multilineTextAlignment(.trailing)
    .frame(width: width, alignment: .trailing)
    .foregroundStyle(Color.spritMint)
  }

  var bookTitle: some View {
    Text(verbatim: attributes.title).privacySensitive()
      .font(.sprit(17, bold: true)).foregroundStyle(.white).lineLimit(1)
  }

  var mark: some View {
    Group {
      if state.pausedSeconds != nil {
        HStack(spacing: 4) {
          Capsule().frame(width: 4.5, height: 15)
          Capsule().frame(width: 4.5, height: 15)
        }
      } else {
        SpritMark()
      }
    }
    .frame(width: 17, height: 17).foregroundStyle(Color.spritMint)
    .accessibilityLabel(status)
  }
}

struct ReadingLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: ReadingAttributes.self) { session in
      VStack(spacing: 10) {
        HStack(spacing: 8) {
          VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 7) {
              session.mark.accessibilityHidden(true)
              Text(session.status).foregroundStyle(Color.spritMint)
            }
            session.bookTitle
            Text(session.goal).foregroundStyle(.white.opacity(0.82))
          }
          .font(.sprit(13)).lineLimit(1).minimumScaleFactor(0.8)
          Spacer(minLength: 0)
          session.clock(25, width: 108)
        }
        session.progress
      }
      .padding(.horizontal, 18).padding(.vertical, 15)
      .activityBackgroundTint(.spritSlate)
      .activitySystemActionForegroundColor(.spritMint)
    } dynamicIsland: { session in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          session.mark
            .frame(width: 24, height: 24)
            .padding(.leading, 6)
        }
        DynamicIslandExpandedRegion(.trailing) { session.clock(19, width: 94).padding(.trailing, 6) }
        DynamicIslandExpandedRegion(.bottom) {
          VStack(alignment: .leading, spacing: 7) {
            session.bookTitle
            Text("\(session.status)   ·   \(session.goal)")
              .font(.sprit(13)).foregroundStyle(.white.opacity(0.8))
              .lineLimit(1).minimumScaleFactor(0.75)
            session.progress
          }
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(.horizontal, 8).padding(.bottom, 6)
        }
      } compactLeading: {
        session.mark
      } compactTrailing: {
        session.clock(15, width: 53)
      } minimal: {
        session.mark
      }
      .keylineTint(.spritMint)
    }
  }
}
