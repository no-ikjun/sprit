import UIKit

private final class InputHost: UIView, UITextFieldDelegate, UITextViewDelegate {
  private let editor: UIView
  private let border: UIColor
  private let focus: UIColor
  private let search: Bool
  private let placeholder = UILabel()
  private let limit: Int?
  private var autofocus: Bool
  private let emit: (String, String) -> Void

  init(_ properties: Properties, emit: @escaping (String, String) -> Void) {
    self.emit = emit
    autofocus = properties["autofocus"] as? Bool == true
    limit = properties["limit"] as? Int
    search = properties["search"] as? Bool == true
    border = (properties["border"] as? NSNumber).map(UIColor.init(argb:)) ?? .separator
    focus = (properties["focus"] as? NSNumber).map(UIColor.init(argb:)) ?? .systemTeal
    if properties["multiline"] as? Bool == true {
      editor = UITextView()
    } else if search {
      editor = UISearchTextField()
    } else {
      editor = UITextField()
    }
    super.init(frame: .zero)
    let hint = properties["hint"] as? String
    let hintColor = (properties["placeholderColor"] as? NSNumber).map(UIColor.init(argb:))
      ?? .placeholderText
    let size = CGFloat((properties["size"] as? NSNumber)?.doubleValue ?? 17)
    let font = search ? UIFont.systemFont(ofSize: size) : SpritButtonFont.regular.withSize(size)
    let ink = (properties["ink"] as? NSNumber).map(UIColor.init(argb:)) ?? .label
    if !search {
      editor.backgroundColor = (properties["canvas"] as? NSNumber).map(UIColor.init(argb:)) ?? .secondarySystemBackground
      editor.layer.cornerRadius = CGFloat((properties["radius"] as? NSNumber)?.doubleValue ?? 12)
      editor.layer.cornerCurve = .continuous
      editor.clipsToBounds = true
      updateBorder(active: false)
    }
    editor.accessibilityLabel = properties["label"] as? String ?? hint
    addSubview(editor)
    if let field = editor as? UITextField {
      field.delegate = self
      field.font = font
      if let hint {
        field.attributedPlaceholder = NSAttributedString(string: hint, attributes: [.foregroundColor: hintColor])
      }
      if !search {
        field.textColor = ink
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 1))
        field.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 1))
        field.leftViewMode = .always
        field.rightViewMode = .always
      }
      field.isSecureTextEntry = properties["secure"] as? Bool == true
      field.autocorrectionType = .no
      field.autocapitalizationType = .none
      field.returnKeyType = search ? .search : .done
      if properties["center"] as? Bool == true { field.textAlignment = .center }
      if properties["number"] as? Bool == true {
        field.keyboardType = .numberPad
        let toolbar = UIToolbar()
        toolbar.items = [.flexibleSpace(), UIBarButtonItem(title: "완료", primaryAction: UIAction {
          [weak field] _ in field?.resignFirstResponder()
        })]
        toolbar.sizeToFit()
        field.inputAccessoryView = toolbar
      }
      field.addTarget(self, action: #selector(editingChanged), for: .editingChanged)
    } else if let area = editor as? UITextView {
      area.delegate = self
      area.font = font
      area.textColor = ink
      area.textContainer.lineFragmentPadding = 0
      area.textContainerInset = .init(top: 12, left: 14, bottom: 12, right: 14)
      placeholder.text = hint
      placeholder.font = font
      placeholder.textColor = hintColor
      placeholder.isAccessibilityElement = false
      area.addSubview(placeholder)
    }
  }

  required init?(coder: NSCoder) { fatalError() }

  override func layoutSubviews() {
    super.layoutSubviews()
    editor.frame = bounds
    placeholder.frame = CGRect(x: 14, y: 12, width: max(0, bounds.width - 28),
                               height: ceil(placeholder.font.lineHeight))
  }

  private func updateBorder(active: Bool) {
    guard !search else { return }
    editor.layer.borderWidth = active ? 2 : 1
    editor.layer.borderColor = (active ? focus : border).cgColor
  }

  func textFieldDidBeginEditing(_ textField: UITextField) { updateBorder(active: true) }
  func textFieldDidEndEditing(_ textField: UITextField) { updateBorder(active: false) }
  func textViewDidBeginEditing(_ textView: UITextView) { updateBorder(active: true) }
  func textViewDidEndEditing(_ textView: UITextView) { updateBorder(active: false) }

  override func didMoveToWindow() {
    super.didMoveToWindow()
    guard window != nil, autofocus else { return }
    autofocus = false
    DispatchQueue.main.async { [weak self] in
      guard let self, self.window != nil else { return }
      self.editor.becomeFirstResponder()
    }
  }

  private var text: String {
    get { (editor as? UITextField)?.text ?? (editor as? UITextView)?.text ?? "" }
    set {
      (editor as? UITextField)?.text = newValue
      (editor as? UITextView)?.text = newValue
      placeholder.isHidden = !newValue.isEmpty
    }
  }

  func setText(_ value: String) {
    if text != value { text = value }
  }

  func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange,
                 replacementString string: String) -> Bool {
    if textField.keyboardType == .numberPad {
      return string.utf8.allSatisfy { (48...57).contains($0) }
    }
    return true
  }

  @objc private func editingChanged() {
    placeholder.isHidden = !text.isEmpty
    // Never replace the IME's marked range while composing Korean syllables.
    if (editor as? UITextInput)?.markedTextRange == nil, let limit, text.count > limit {
      text = String(text.prefix(limit))
    }
    emit("change", text)
  }

  func textViewDidChange(_ textView: UITextView) { editingChanged() }

  func textFieldShouldReturn(_ textField: UITextField) -> Bool {
    textField.resignFirstResponder()
    emit("submit", text)
    return true
  }
}

extension SpritControl: UIPickerViewDataSource, UIPickerViewDelegate {
  func installInput(_ properties: Properties) {
    let field = InputHost(properties) { [weak self] in self?.send($0, $1) }
    embed(field)
    var appliedRevision: Int?
    update = { values in
      let revision = values["revision"] as? Int ?? 0
      guard revision != appliedRevision else { return }
      appliedRevision = revision
      field.setText(values["text"] as? String ?? "")
    }
  }

  func installHours(_ properties: Properties) {
    let hours = UIPickerView()
    hours.dataSource = self
    hours.delegate = self
    embed(hours)
    update = { values in
      let selection = [values["period"] as? Int ?? 0, values["hour"] as? Int ?? 0]
      for (index, row) in selection.enumerated() where hours.selectedRow(inComponent: index) != row {
        if (0..<hours.numberOfRows(inComponent: index)).contains(row) {
          hours.selectRow(row, inComponent: index, animated: false)
        }
      }
    }
  }

  func numberOfComponents(in pickerView: UIPickerView) -> Int { 2 }

  func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
    component == 0 ? 2 : 12
  }

  func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
    component == 0 ? ["오전", "오후"][row] : "\(row + 1) : 00"
  }

  func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
    send("change", [pickerView.selectedRow(inComponent: 0), pickerView.selectedRow(inComponent: 1)])
  }
}

// Keep the wheel, navigation buttons and dismissal gesture on one UIKit sheet.
final class SpritPickerSheet: UIViewController, UISheetPresentationControllerDelegate {
  private let picker = UIDatePicker()
  private var completion: ((Int64?) -> Void)?

  init(properties: Properties, completion: @escaping (Int64?) -> Void) {
    self.completion = completion
    super.init(nibName: nil, bundle: nil)
    modalPresentationStyle = .pageSheet
    if let sheet = sheetPresentationController {
      sheet.delegate = self
      sheet.prefersGrabberVisible = true
      if #available(iOS 16.0, *) {
        sheet.detents = [.custom { min(304, $0.maximumDetentValue) }]
      } else {
        sheet.detents = [.medium()]
      }
    }
    picker.preferredDatePickerStyle = .wheels
    picker.locale = Locale(identifier: "ko_KR")
    if properties["time"] as? Bool == true {
      picker.datePickerMode = .time
    } else {
      picker.datePickerMode = .date
      picker.minimumDate = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2000, month: 1, day: 1))
      picker.maximumDate = Date()
    }
    if let milliseconds = properties["initial"] as? NSNumber {
      picker.date = Date(timeIntervalSince1970: milliseconds.doubleValue / 1000)
    }
  }

  required init?(coder: NSCoder) { fatalError() }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .systemBackground
    let bar = UINavigationBar()
    let item = UINavigationItem(title: picker.datePickerMode == .time ? "독서 시간" : "독서 날짜")
    item.leftBarButtonItem = UIBarButtonItem(title: "취소", primaryAction: UIAction { [weak self] _ in
      self?.finish(nil)
    })
    item.rightBarButtonItem = UIBarButtonItem(title: "확인", primaryAction: UIAction { [weak self] _ in
      guard let self else { return }
      self.finish(Int64((self.picker.date.timeIntervalSince1970 * 1000).rounded()))
    })
    bar.items = [item]
    for child in [bar, picker] {
      view.addSubview(child)
      child.translatesAutoresizingMaskIntoConstraints = false
    }
    let safe = view.safeAreaLayoutGuide
    NSLayoutConstraint.activate([
      bar.topAnchor.constraint(equalTo: safe.topAnchor, constant: 16),
      bar.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
      bar.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
      picker.topAnchor.constraint(equalTo: bar.bottomAnchor),
      picker.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
      picker.widthAnchor.constraint(lessThanOrEqualTo: safe.widthAnchor),
      picker.bottomAnchor.constraint(lessThanOrEqualTo: safe.bottomAnchor),
    ])
  }

  private func finish(_ date: Int64?) {
    guard let completion else { return }
    self.completion = nil
    dismiss(animated: true) { completion(date) }
  }

  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    completion?(nil)
    completion = nil
  }
}
