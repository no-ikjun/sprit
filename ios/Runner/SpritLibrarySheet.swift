import Flutter
import UIKit

/// UIKit owns the draft until Flutter acknowledges a successful save.
final class SpritLibrarySheet: UIViewController, UISheetPresentationControllerDelegate,
                               UITableViewDataSource, UITableViewDelegate, UITextViewDelegate {
  enum Kind: String { case filter, order, report }
  private let kind: Kind
  private let channel: FlutterMethodChannel
  private let values: Properties
  private let titles: [String]
  private var indices: [Int]
  private var selection: Set<Int>
  private var completion: ((Bool) -> Void)?
  private let editor = UITextView()
  private let table = UITableView(frame: .zero, style: .plain)
  private let item = UINavigationItem()
  private var saving = false

  init(kind: Kind, values: Properties, channel: FlutterMethodChannel, completion: @escaping (Bool) -> Void) {
    self.kind = kind
    self.channel = channel
    self.values = values
    self.completion = completion
    titles = values["items"] as? [String] ?? []
    let initial = values["indices"] as? [Int] ?? []
    selection = Set(initial)
    indices = kind == .order && initial.sorted() == Array(titles.indices) ? initial : Array(titles.indices)
    super.init(nibName: nil, bundle: nil)
    modalPresentationStyle = .pageSheet
    overrideUserInterfaceStyle = .light
    if let sheet = sheetPresentationController {
      sheet.delegate = self
      sheet.prefersGrabberVisible = true
      if #available(iOS 16.0, *) {
        let height: CGFloat = kind == .report ? 620 : kind == .order ? 386 : 330
        sheet.detents = [.custom { min(height, $0.maximumDetentValue) }]
      } else {
        sheet.detents = kind == .filter ? [.medium(), .large()] : [.large()]
      }
    }
  }

  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

  private func color(_ key: String, _ fallback: UIColor) -> UIColor {
    (values[key] as? NSNumber).map(UIColor.init(argb:)) ?? fallback
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .systemBackground
    view.tintColor = color("action", .systemTeal)
    let bar = UINavigationBar()
    item.title = values["title"] as? String
    item.leftBarButtonItem = UIBarButtonItem(title: "취소", primaryAction: UIAction { [weak self] _ in
      self?.cancel()
    })
    item.rightBarButtonItem = UIBarButtonItem(title: "완료", primaryAction: UIAction { [weak self] _ in
      self?.save()
    })
    bar.titleTextAttributes = [.font: SpritButtonFont.medium.withSize(17), .foregroundColor: color("ink", .label)]
    bar.items = [item]
    let note = UILabel()
    note.text = values["note"] as? String
    note.font = SpritButtonFont.regular.withSize(14)
    note.textColor = color("secondary", .secondaryLabel)
    note.setContentCompressionResistancePriority(.required, for: .vertical)
    let content: UIView = kind == .report ? editor : table
    for child in [bar, note, content] {
      view.addSubview(child)
      child.translatesAutoresizingMaskIntoConstraints = false
    }
    let safe = view.safeAreaLayoutGuide
    NSLayoutConstraint.activate([
      bar.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
      bar.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
      bar.topAnchor.constraint(equalTo: safe.topAnchor, constant: 16),
      note.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 24),
      note.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -24),
    ])
    if kind == .report {
      editor.backgroundColor = color("canvas", .secondarySystemBackground)
      editor.layer.cornerRadius = 12
      editor.layer.cornerCurve = .continuous
      editor.textContainerInset = .init(top: 16, left: 11, bottom: 16, right: 11)
      editor.font = SpritButtonFont.regular.withSize(16)
      editor.textColor = color("ink", .label)
      editor.accessibilityLabel = "독후감 본문"
      editor.text = values["text"] as? String
      editor.delegate = self
      editor.keyboardDismissMode = .interactive
      NSLayoutConstraint.activate([
        editor.topAnchor.constraint(equalTo: bar.bottomAnchor, constant: 16),
        editor.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 20),
        editor.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -20),
        note.topAnchor.constraint(equalTo: editor.bottomAnchor, constant: 12),
        note.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor, constant: -12),
      ])
    } else {
      table.dataSource = self
      table.delegate = self
      table.rowHeight = 60
      table.separatorInset = .init(top: 0, left: 24, bottom: 0, right: 24)
      table.contentInsetAdjustmentBehavior = .never
      table.alwaysBounceVertical = false
      table.isEditing = kind == .order
      table.allowsSelection = kind == .filter
      NSLayoutConstraint.activate([
        note.topAnchor.constraint(equalTo: bar.bottomAnchor, constant: 14),
        table.topAnchor.constraint(equalTo: note.bottomAnchor, constant: 10),
        table.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
        table.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
        table.bottomAnchor.constraint(equalTo: safe.bottomAnchor),
      ])
    }
    updateActions()
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    if kind == .report { editor.becomeFirstResponder() }
  }

  private var edited: Bool { kind == .report && editor.text != values["text"] as? String }

  private func updateActions() {
    isModalInPresentation = saving || edited
    item.leftBarButtonItem?.isEnabled = !saving
    let valid = kind == .report ? !editor.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
      : kind == .order || !selection.isEmpty
    item.rightBarButtonItem?.isEnabled = !saving && valid
  }

  func textViewDidChange(_ textView: UITextView) { updateActions() }

  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { indices.count }

  func tableView(_ tableView: UITableView, cellForRowAt path: IndexPath) -> UITableViewCell {
    let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
    let id = indices[path.row]
    var text = cell.defaultContentConfiguration()
    text.text = titles[id]
    text.textProperties.font = SpritButtonFont.regular.withSize(16)
    text.textProperties.color = color("ink", .label)
    text.directionalLayoutMargins.leading = 24
    cell.contentConfiguration = text
    if kind == .order {
      cell.showsReorderControl = true
      cell.selectionStyle = .none
      // Keep the lifted row opaque when UIKit switches to its reorder state.
      cell.automaticallyUpdatesBackgroundConfiguration = false
      var background = UIBackgroundConfiguration.clear()
      background.backgroundColor = .systemBackground
      cell.backgroundConfiguration = background
      cell.contentView.backgroundColor = .systemBackground
      cell.configurationUpdateHandler = { row, state in
        row.layer.shadowColor = UIColor.black.cgColor
        row.layer.shadowOffset = CGSize(width: 0, height: 2)
        row.layer.shadowRadius = 8
        row.layer.shadowOpacity = state.isReordering ? 0.1 : 0
        row.clipsToBounds = !state.isReordering
      }
    }
    if kind == .filter {
      let checked = selection.contains(id)
      let icon = UIImageView(image: UIImage(systemName: checked ? "checkmark.square.fill" : "square",
        withConfiguration: UIImage.SymbolConfiguration(pointSize: 22)))
      icon.tintColor = checked ? view.tintColor : color("secondary", .secondaryLabel)
      cell.accessoryView = icon
      cell.accessibilityTraits = checked ? [.button, .selected] : .button
    }
    return cell
  }

  func tableView(_ tableView: UITableView, didSelectRowAt path: IndexPath) {
    guard kind == .filter else { return }
    let id = indices[path.row]
    if !selection.insert(id).inserted { selection.remove(id) }
    table.reloadRows(at: [path], with: .none)
    updateActions()
  }

  func tableView(_ tableView: UITableView, editingStyleForRowAt path: IndexPath) -> UITableViewCell.EditingStyle { .none }
  func tableView(_ tableView: UITableView, shouldIndentWhileEditingRowAt path: IndexPath) -> Bool { false }
  func tableView(_ tableView: UITableView, canMoveRowAt path: IndexPath) -> Bool { kind == .order }
  func tableView(_ tableView: UITableView, moveRowAt from: IndexPath, to: IndexPath) {
    let id = indices.remove(at: from.row)
    indices.insert(id, at: to.row)
  }

  private func save() {
    guard !saving, item.rightBarButtonItem?.isEnabled == true else { return }
    editor.unmarkText()
    let draft: Any
    switch kind {
    case .filter: draft = selection.sorted()
    case .order: draft = indices
    case .report: draft = editor.text ?? ""
    }
    saving = true
    updateActions()
    table.isUserInteractionEnabled = false
    editor.isEditable = false
    channel.invokeMethod("save", arguments: draft) { [weak self] result in
      guard let self else { return }
      if result as? Bool == true { self.finish(true); return }
      self.saving = false
      self.updateActions()
      self.table.isUserInteractionEnabled = true
      self.editor.isEditable = true
      let alert = UIAlertController(title: "저장하지 못했어요", message: "잠시 후 다시 시도해주세요.", preferredStyle: .alert)
      alert.addAction(UIAlertAction(title: "확인", style: .default))
      self.present(alert, animated: true)
    }
  }

  private func cancel() {
    guard !saving else { return }
    guard edited else { finish(false); return }
    let alert = UIAlertController(title: "수정한 내용을 버릴까요?", message: nil, preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: "계속 작성", style: .cancel))
    alert.addAction(UIAlertAction(title: "버리기", style: .destructive) { [weak self] _ in self?.finish(false) })
    present(alert, animated: true)
  }

  private func finish(_ saved: Bool) {
    guard let completion else { return }
    self.completion = nil
    dismiss(animated: true) { completion(saved) }
  }

  func presentationControllerDidAttemptToDismiss(_ presentationController: UIPresentationController) { cancel() }
  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    completion?(false)
    completion = nil
  }
}
