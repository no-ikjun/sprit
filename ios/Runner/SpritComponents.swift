import CoreText
import Flutter
import SwiftUI
import UIKit

// Flutter's font manifest does not register its font families with UIKit.
// Share the bundled face without installing a second copy in the app target.
enum SpritButtonFont {
  static let medium = load("Medium", weight: .medium)
  static let regular = load("Regular", weight: .regular)

  private static func load(_ variant: String, weight: UIFont.Weight) -> UIFont {
    let key = FlutterDartProject.lookupKey(forAsset: "assets/fonts/IBMPlexSansKR-\(variant).ttf")
    guard let url = Bundle.main.url(forResource: key, withExtension: nil),
          let provider = CGDataProvider(url: url as CFURL),
          let face = CGFont(provider) else {
      NSLog("SPRIT: missing IBM Plex Sans KR at %@", key)
      return .systemFont(ofSize: 16, weight: weight)
    }
    return CTFontCreateWithGraphicsFont(face, 16, nil, nil) as UIFont
  }
}

// Flutter owns the scroll position. A single, stationary UIKit backdrop also
// blurs platform views passing under the toolbar without per-frame messages.
final class SpritScrollEdge: UIView {
  private let canvas: UIColor
  private let fadeHeight: CGFloat?
  private let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialLight))
  private let tint = CAGradientLayer()

  init(canvas: UIColor, fadeHeight: CGFloat?) {
    self.canvas = canvas
    self.fadeHeight = fadeHeight
    super.init(frame: .zero)
    addSubview(blur)
    if fadeHeight != nil {
      tint.colors = [1.0, 0.88, 0.49, 0.12, 0.0].map { canvas.withAlphaComponent($0).cgColor }
    } else {
      tint.colors = [0.96, 0.74, 0.40, 0.0].map { canvas.withAlphaComponent($0).cgColor }
      tint.locations = [0, 0.43, 0.80, 1]
    }
    layer.addSublayer(tint)
    NotificationCenter.default.addObserver(self, selector: #selector(updateTransparency),
      name: UIAccessibility.reduceTransparencyStatusDidChangeNotification, object: nil)
    updateTransparency()
  }

  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

  @objc private func updateTransparency() {
    let solid = UIAccessibility.isReduceTransparencyEnabled
    backgroundColor = solid ? canvas : .clear
    blur.isHidden = solid
    tint.isHidden = solid
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    guard !bounds.isEmpty, blur.frame != bounds else { return }
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    blur.frame = bounds
    tint.frame = bounds
    // UIVisualEffectView copies its mask. Reapply after rotation or resizing.
    let mask = UIView(frame: bounds)
    let fade = CAGradientLayer()
    fade.frame = mask.bounds
    if let fadeHeight {
      // Protect the whole wordmark, independent of the status bar height.
      let start = CGPoint(x: 0.5, y: max(0, 1 - fadeHeight / bounds.height))
      tint.startPoint = start
      fade.startPoint = start
      fade.colors = [UIColor.black.cgColor, UIColor.clear.cgColor]
    } else {
      fade.colors = [1.0, 1.0, 0.88, 0.0].map { UIColor.black.withAlphaComponent($0).cgColor }
      fade.locations = [0, 0.60, 0.81, 1]
    }
    mask.layer.addSublayer(fade)
    blur.mask = mask
    CATransaction.commit()
  }
}

private final class TabSelection: ObservableObject {
  @Published var index = 0
}

private struct SpritTabBar: View {
  @ObservedObject var selection: TabSelection
  let vertical: Bool
  let mint: Color
  let timerColor: Color
  let timerIconColor: Color
  let selectedColor: Color
  let select: (Int) -> Void
  let record: () -> Void
  @Namespace private var highlight
  @GestureState private var preview: Int?
  @Environment(\.layoutDirection) private var direction
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  @ViewBuilder private var buttons: some View {
    tab(0, "홈", "house")
    tab(1, "기록", "chart.bar")
    Button(action: record) {
      Image("SpritTimer").resizable().scaledToFit()
        .frame(width: 24, height: 28)
        .foregroundStyle(timerIconColor)
        .frame(width: vertical ? 40 : 46, height: vertical ? 40 : 46)
        .background(Circle().fill(timerColor))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
    }
    .accessibilityLabel("기록하기")
    .accessibilityHint("독서 타이머 설정 열기")
    .zIndex(1)
    tab(2, "소셜", "person.2")
    tab(3, "내 서재", "books.vertical")
  }

  private var highlighted: Int { preview ?? selection.index }

  var body: some View {
    GeometryReader { geometry in
      Group {
        if vertical {
          VStack(spacing: 0) { buttons }
        } else {
          HStack(spacing: 0) { buttons }
        }
      }
      .contentShape(Rectangle())
      .highPriorityGesture(slide(length: vertical ? geometry.size.height : geometry.size.width))
    }
    .padding(vertical ? 2 : 5)
    .frame(height: vertical ? nil : 64)
    .modifier(TabBarSurface())
    .buttonStyle(.plain)
    .animation(reduceMotion ? nil : .easeInOut(duration: 0.18), value: highlighted)
    .padding(.horizontal, vertical ? 0 : 20)
    .frame(maxHeight: .infinity)
    .environment(\.colorScheme, .light)
  }

  // Preview locally. Only a release on a destination should load a Flutter page.
  private func slide(length: CGFloat) -> some Gesture {
    DragGesture(minimumDistance: 10)
      .updating($preview) { drag, preview, _ in
        if let index = destination(drag, length: length) { preview = index }
      }
      .onEnded { drag in
        guard let index = destination(drag, length: length), index != selection.index else { return }
        selection.index = index
        select(index)
      }
  }

  private func destination(_ drag: DragGesture.Value, length: CGFloat) -> Int? {
    let delta = drag.translation
    let along = vertical ? delta.height : delta.width
    let across = vertical ? delta.width : delta.height
    guard length > 0, abs(along) > abs(across) else { return nil }
    let x = direction == .rightToLeft ? length - drag.location.x : drag.location.x
    let position = vertical ? drag.location.y : x
    let slot = min(4, max(0, Int(position * 5 / length)))
    // The center timer is tap-only, even when a slide ends on it.
    return [0, 1, nil, 2, 3][slot]
  }

  private func tab(_ index: Int, _ name: String, _ symbol: String) -> some View {
    let active = highlighted == index
    return Button { select(index) } label: {
      VStack(spacing: 2) {
        Image(systemName: symbol + (active ? ".fill" : ""))
          .font(.system(size: 20, weight: .medium)).frame(height: 23)
        Text(name).font(.system(size: 11, weight: .semibold)).lineLimit(1)
      }
      .foregroundStyle(active ? selectedColor : Color.primary)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background {
        if active {
          Capsule().fill(mint.opacity(0.16))
            .matchedGeometryEffect(id: "selected", in: highlight)
        }
      }
      .contentShape(Rectangle())
    }
    .accessibilityLabel(name)
    .accessibilityAddTraits(selection.index == index ? .isSelected : [])
  }
}

private struct TabBarSurface: ViewModifier {
  @ViewBuilder func body(content: Content) -> some View {
    if #available(iOS 26.0, *) {
      content.glassEffect(.regular, in: Capsule())
    } else {
      content.background(.regularMaterial, in: Capsule())
    }
  }
}

extension SpritControl {
  func installTabs(_ properties: Properties, parent: UIViewController?) {
    func color(_ key: String, fallback: UIColor = .label) -> Color {
      Color(uiColor: (properties[key] as? NSNumber).map(UIColor.init(argb:)) ?? fallback)
    }
    let selection = TabSelection()
    let bar = SpritTabBar(
      selection: selection, vertical: properties["vertical"] as? Bool == true,
      mint: Color(uiColor: view().tintColor),
      timerColor: color("timerColor", fallback: view().tintColor),
      timerIconColor: color("timerIconColor"),
      selectedColor: color("selectedColor"),
      select: { [weak self] in self?.send("tab", $0) },
      record: { [weak self] in self?.send("record") }
    )
    hostSwiftUI(bar, parent: parent)
    update = { values in
      guard let index = values["index"] as? Int, (0..<4).contains(index),
            index != selection.index else { return }
      selection.index = index
    }
  }

  func installNavigation(_ properties: Properties) {
    let bar = UINavigationBar()
    let appearance = UINavigationBarAppearance()
    appearance.configureWithTransparentBackground()
    bar.standardAppearance = appearance
    bar.scrollEdgeAppearance = appearance
    bar.tintColor = .label
    let item = UINavigationItem()
    if properties["back"] as? Bool == true {
      let back = UIBarButtonItem(image: UIImage(systemName: "chevron.backward"),
                                 primaryAction: UIAction { [weak self] _ in self?.send("back") })
      back.accessibilityLabel = "뒤로"
      item.leftBarButtonItem = back
    }
    bar.items = [item]
    embed(bar)
    update = { item.title = $0["title"] as? String }
  }

  func installButton(_ properties: Properties) {
    let button = UIButton(type: .system)
    button.addAction(UIAction { [weak self] _ in self?.send("tap") }, for: .primaryActionTriggered)
    embed(button)
    // Keep both picker symbols outside the centered, changing title.
    var pickerIcons: (UIImageView, UIImageView)?
    update = { values in
      let color = (values["color"] as? NSNumber).map(UIColor.init(argb:))
      let plain = values["plain"] as? Bool == true
      let leading = values["leading"] as? Bool == true
      let compact = values["compact"] as? Bool == true
      // StandardMessageCodec represents a null map value as NSNull.
      let title = values["title"] as? String
      let iconOnly = title?.isEmpty ?? true
      let filled = !plain && (!iconOnly || color != nil)
      var config: UIButton.Configuration = filled ? .filled() : .plain()
      if #available(iOS 26.0, *), values["barAction"] as? Bool == true {
        config = .glass()
        config.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
      }
      button.contentHorizontalAlignment = leading ? .leading : .center
      config.cornerStyle = iconOnly ? .capsule : .fixed
      config.background.cornerRadius = (values["radius"] as? NSNumber)?.doubleValue ?? 8
      config.contentInsets = .init(top: 0, leading: 4, bottom: 0, trailing: 4)
      config.title = title
      config.titleLineBreakMode = .byTruncatingTail
      if filled {
        config.baseBackgroundColor = color ?? .secondarySystemFill
        config.background.strokeWidth = 0
        if compact {
          // The pill is 30 pt high inside the full 44 pt UIButton.
          config.background.backgroundInsets = .init(top: 7, leading: 0, bottom: 7, trailing: 0)
          config.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 12)
        }
      }
      config.baseForegroundColor = (values["foregroundColor"] as? NSNumber).map(UIColor.init(argb:))
        ?? (values["darkText"] as? Bool == false ? .white : .label)
      if let symbol = values["pickerSymbol"] as? String {
        if pickerIcons == nil {
          let left = UIImageView()
          let right = UIImageView(image: UIImage(systemName: "chevron.down",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 11, weight: .medium)))
          for icon in [left, right] {
            icon.translatesAutoresizingMaskIntoConstraints = false
            icon.isAccessibilityElement = false
            button.addSubview(icon)
            icon.centerYAnchor.constraint(equalTo: button.centerYAnchor).isActive = true
          }
          left.leadingAnchor.constraint(equalTo: button.leadingAnchor, constant: 12).isActive = true
          right.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -12).isActive = true
          pickerIcons = (left, right)
        }
        pickerIcons?.0.image = UIImage(systemName: symbol,
          withConfiguration: UIImage.SymbolConfiguration(pointSize: 16))
        pickerIcons?.0.tintColor = (values["pickerTint"] as? NSNumber).map(UIColor.init(argb:))
        pickerIcons?.1.tintColor = (values["pickerChevron"] as? NSNumber).map(UIColor.init(argb:))
        config.contentInsets = .init(top: 0, leading: 33, bottom: 0, trailing: 33)
        config.background.strokeColor = (values["pickerBorder"] as? NSNumber).map(UIColor.init(argb:))
        config.background.strokeWidth = 1
      } else if let (left, right) = pickerIcons {
        left.removeFromSuperview()
        right.removeFromSuperview()
        pickerIcons = nil
      }
      if let symbol = values["symbol"] as? String {
        config.image = UIImage(systemName: symbol)
        config.imagePadding = values["barAction"] as? Bool == true ? 0 : (compact ? 4 : (leading ? 12 : 6))
        if symbol == "chevron.down" && !iconOnly {
          config.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 11, weight: .medium)
        }
        let checked = values["checked"] as? Bool
        if symbol.hasPrefix("chevron.") || symbol.contains("square") && checked != nil {
          config.imagePlacement = .trailing
        }
        if let checked {
          config.baseForegroundColor = checked ? .label : .secondaryLabel
          if checked {
            config.image = config.image?.withTintColor(button.tintColor, renderingMode: .alwaysOriginal)
          }
          button.accessibilityTraits = checked ? [.button, .selected] : .button
        }
      }
      if let asset = values["asset"] as? String,
         let path = Bundle.main.path(forResource: FlutterDartProject.lookupKey(forAsset: asset), ofType: nil),
         let image = UIImage(contentsOfFile: path) {
        let size = CGSize(width: 18, height: 18 * image.size.height / image.size.width)
        config.image = UIGraphicsImageRenderer(size: size).image { _ in
          image.draw(in: CGRect(origin: .zero, size: size))
        }.withRenderingMode(.alwaysOriginal)
        config.imagePadding = 8
      }
      if !iconOnly {
        let size = (values["fontSize"] as? NSNumber)?.doubleValue ?? (plain && !leading ? 14 : 16)
        let font = SpritButtonFont.medium.withSize(size)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attrs in
          var result = attrs
          result.font = font
          return result
        }
      }
      button.configuration = config
      button.accessibilityLabel = values["label"] as? String ?? config.title
      button.titleLabel?.adjustsFontSizeToFitWidth = true
      button.titleLabel?.minimumScaleFactor = 0.72
    }
  }

  func installSegments(_ properties: Properties) {
    let segments = UISegmentedControl(items: properties["items"] as? [String] ?? [])
    segments.addAction(UIAction { [weak self, weak segments] _ in
      self?.send("change", segments?.selectedSegmentIndex)
    }, for: .valueChanged)
    embed(segments)
    update = { segments.selectedSegmentIndex = $0["index"] as? Int ?? 0 }
  }

  func installSwitch(_ properties: Properties) {
    let toggle = UISwitch()
    toggle.addAction(UIAction { [weak self, weak toggle] _ in
      self?.send("change", toggle?.isOn)
    }, for: .valueChanged)
    // Keep sheet labels in the same layer as their switch. Flutter text between
    // platform views can be obscured by the timer's controls underneath.
    var labels: (UILabel, UILabel)?
    if properties["detail"] is String {
      let title = UILabel()
      let detail = UILabel()
      title.font = SpritButtonFont.medium.withSize(18)
      detail.font = SpritButtonFont.medium.withSize(12)
      detail.numberOfLines = 2
      title.isAccessibilityElement = false
      detail.isAccessibilityElement = false
      let copy = UIStackView(arrangedSubviews: [title, detail])
      copy.axis = .vertical
      let row = UIStackView(arrangedSubviews: [copy, toggle])
      row.alignment = .center
      row.spacing = 8
      toggle.setContentHuggingPriority(.required, for: .horizontal)
      toggle.setContentCompressionResistancePriority(.required, for: .horizontal)
      embed(row)
      labels = (title, detail)
    } else {
      embed(toggle, fill: false)
    }
    update = { values in
      if let (title, detail) = labels {
        title.text = values["label"] as? String
        detail.text = values["detail"] as? String
        title.textColor = (values["ink"] as? NSNumber).map(UIColor.init(argb:))
        detail.textColor = (values["secondary"] as? NSNumber).map(UIColor.init(argb:))
        toggle.accessibilityHint = detail.text
      }
      if let tint = values["tint"] as? NSNumber { toggle.onTintColor = UIColor(argb: tint) }
      toggle.isEnabled = values["enabled"] as? Bool ?? true
      toggle.accessibilityLabel = values["label"] as? String
      toggle.setOn(values["value"] as? Bool == true, animated: toggle.window != nil)
    }
  }

  func installSlider() {
    let slider = UISlider()
    slider.accessibilityLabel = "독서 시간"
    slider.addAction(UIAction { [weak self, weak slider] _ in
      if let slider { self?.send("change", Double(slider.value)) }
    }, for: .valueChanged)
    embed(slider)
    update = { values in
      if !slider.isTracking, let value = values["value"] as? NSNumber {
        slider.value = value.floatValue
      }
    }
  }

  func installMenu(_ properties: Properties) {
    let button = UIButton(type: .system)
    button.showsMenuAsPrimaryAction = true
    if properties["shortTitle"] != nil {
      button.addAction(UIAction { [weak self] _ in self?.send("open") }, for: .menuActionTriggered)
    }
    embed(button)
    update = { [weak self] values in
      let titles = values["items"] as? [String] ?? []
      let selected = values["index"] as? Int ?? -1
      let symbol = values["symbol"] as? String
      var config: UIButton.Configuration = symbol == nil ? .gray() : .plain()
      let icons = values["icons"] as? [String] ?? []
      let destructive = values["destructive"] as? Int
      if let shortTitle = values["shortTitle"] as? String {
        config = .plain()
        config.title = shortTitle
        config.background.backgroundColor = (values["background"] as? NSNumber).map(UIColor.init(argb:))
        config.cornerStyle = .fixed
        config.background.cornerRadius = 9
        config.background.backgroundInsets = .init(top: 3, leading: 0, bottom: 3, trailing: 0)
        config.contentInsets = .init(top: 0, leading: 4, bottom: 0, trailing: 4)
        config.image = UIImage(systemName: "chevron.down",
          withConfiguration: UIImage.SymbolConfiguration(pointSize: 11, weight: .medium))
        config.imagePlacement = .trailing
        config.imagePadding = 6
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attrs in
          var result = attrs
          result.font = SpritButtonFont.medium.withSize(14)
          return result
        }
      } else if let symbol {
        config.image = UIImage(systemName: symbol)
        config.contentInsets = .zero
      } else {
        config.title = titles.indices.contains(selected) ? titles[selected] : values["hint"] as? String
        config.image = UIImage(systemName: "chevron.up.chevron.down")
        config.imagePlacement = .trailing
        config.imagePadding = 8
        if let border = values["border"] as? NSNumber {
          config.background.backgroundColor = (values["background"] as? NSNumber).map(UIColor.init(argb:))
          config.background.strokeColor = UIColor(argb: border)
          config.background.strokeWidth = 1
          config.cornerStyle = .fixed
          config.background.cornerRadius = 10
          config.contentInsets = .init(top: 0, leading: 6, bottom: 0, trailing: 6)
          config.image = UIImage(systemName: "chevron.down",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 11, weight: .medium))
          config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var result = attributes
            result.font = SpritButtonFont.medium.withSize(15)
            return result
          }
        }
      }
      config.baseForegroundColor = (values["foreground"] as? NSNumber).map(UIColor.init(argb:)) ?? .label
      button.configuration = config
      button.accessibilityLabel = values["label"] as? String ?? config.title
      button.menu = UIMenu(children: titles.enumerated().map { index, title in
        let image = icons.indices.contains(index) ? UIImage(systemName: icons[index]) : nil
        return UIAction(title: title, image: image, attributes: index == destructive ? .destructive : [],
                        state: index == selected ? .on : .off) { [weak self] _ in
          self?.send("change", index)
        }
      })
    }
  }

  func installSpinner(_ properties: Properties) {
    let large = (properties["radius"] as? Double ?? 10) >= 15
    let spinner = UIActivityIndicatorView(style: large ? .large : .medium)
    if let color = properties["color"] as? NSNumber { spinner.color = UIColor(argb: color) }
    spinner.accessibilityLabel = "불러오는 중"
    spinner.startAnimating()
    embed(spinner)
  }
}

extension SpritControl {
  func installRating() {
    let stars = (1...5).map { score in
      let star = UIButton(type: .system)
      star.accessibilityLabel = "\(score)점"
      star.addAction(UIAction { [weak self] _ in self?.send("change", score) },
                     for: .primaryActionTriggered)
      return star
    }
    let row = UIStackView(arrangedSubviews: stars)
    row.distribution = .fillEqually
    embed(row)
    update = { values in
      let score = values["score"] as? Int ?? 0
      for (index, star) in stars.enumerated() {
        let filled = index < score
        star.tintColor = filled ? .systemYellow : .tertiaryLabel
        star.setImage(UIImage(systemName: filled ? "star.fill" : "star"), for: .normal)
        star.accessibilityTraits = score == index + 1 ? [.button, .selected] : .button
      }
    }
  }
}
