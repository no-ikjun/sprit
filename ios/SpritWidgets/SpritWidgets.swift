import SwiftUI
import WidgetKit

@main
struct SpritWidgets: WidgetBundle {
  var body: some Widget {
    ReadingSummaryWidget()
    ReadingLiveActivity()
  }
}

extension Color {
  static let spritMint = Color(red: 131/255, green: 209/255, blue: 214/255)
  static let spritSlate = Color(red: 35/255, green: 50/255, blue: 56/255)
}

extension Font {
  static func sprit(_ size: CGFloat, bold: Bool = false) -> Font {
    .custom(bold ? "IBMPlexSansKR-SemiBold" : "IBMPlexSansKR-Medium", size: size)
  }
}

// Same outline as the app's book_icon.svg, tinted for each surface.
struct BookMark: Shape {
  func path(in rect: CGRect) -> Path {
    var p = Path()
    p.move(to: CGPoint(x: 2, y: 27))
    p.addLine(to: CGPoint(x: 2, y: 5))
    p.addQuadCurve(to: CGPoint(x: 5, y: 2), control: CGPoint(x: 2, y: 2))
    p.addLine(to: CGPoint(x: 27, y: 2))
    p.addLine(to: CGPoint(x: 27, y: 24))
    p.addLine(to: CGPoint(x: 5, y: 24))
    p.addArc(center: CGPoint(x: 5, y: 27), radius: 3,
             startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: true)
    p.addLine(to: CGPoint(x: 27, y: 30))
    p.move(to: CGPoint(x: 8, y: 2))
    p.addLines([CGPoint(x: 8, y: 2), CGPoint(x: 8, y: 14), CGPoint(x: 12, y: 11),
                CGPoint(x: 16, y: 14), CGPoint(x: 16, y: 2)])
    return p.strokedPath(.init(lineWidth: 2.12, lineCap: .round, lineJoin: .round))
      .applying(.init(scaleX: rect.width / 28, y: rect.height / 32))
  }
}
