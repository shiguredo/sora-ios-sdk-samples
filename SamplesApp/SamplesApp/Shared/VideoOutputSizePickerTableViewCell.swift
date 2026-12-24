import UIKit

/// 映像出力サイズの選択肢です。
private enum VideoOutputSizeOptions {
  /// 出力サイズを指定しない選択肢と、2 以上の偶数だけのプリセットです。
  static let list: [(title: String, size: (width: Int32, height: Int32)?)] = [
    ("指定しない", nil),
    ("640x360", (640, 360)),
    ("360x640", (360, 640)),
    ("1280x720", (1280, 720)),
    ("720x1280", (720, 1280)),
    ("1920x1080", (1920, 1080)),
    ("1080x1920", (1080, 1920)),
  ]
}

/// 映像出力サイズ設定用の UITableViewCell です。
class VideoOutputSizePickerTableViewCell: UITableViewCell, UIPickerViewDelegate,
  UIPickerViewDataSource
{
  @IBOutlet weak var titleLabel: UILabel!
  @IBOutlet weak var valueTextField: UITextField!

  private let pickerView = UIPickerView()
  private var selectedIndex = 0

  /// 選択されている映像出力サイズを返します。指定しない場合は nil を返します。
  var selectedOutputSize: (width: Int32, height: Int32)? {
    VideoOutputSizeOptions.list[selectedIndex].size
  }

  // UIKit の awakeFromNib() は nonisolated であるため、
  // デフォルト MainActor 隔離の下でも override を nonisolated にする必要がある。
  // awakeFromNib() は main thread で呼ばれるため、MainActor.assumeIsolated で移行する。
  nonisolated override func awakeFromNib() {
    super.awakeFromNib()
    MainActor.assumeIsolated {
      configurePicker()
    }
  }

  /// セルがタップされた際に picker を表示するために呼び出されます。
  func focusPicker() {
    valueTextField.becomeFirstResponder()
  }

  private func configurePicker() {
    valueTextField.inputView = pickerView
    pickerView.delegate = self
    pickerView.dataSource = self
    pickerView.selectRow(selectedIndex, inComponent: 0, animated: false)
    valueTextField.text = VideoOutputSizeOptions.list[selectedIndex].title

    let toolbar = UIToolbar()
    toolbar.sizeToFit()
    toolbar.setItems(
      [
        UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
        UIBarButtonItem(title: "完了", style: .done, target: self, action: #selector(onDoneButton)),
      ],
      animated: false)
    valueTextField.inputAccessoryView = toolbar
  }

  @objc private func onDoneButton() {
    valueTextField.resignFirstResponder()
  }

  // MARK: UIPickerViewDataSource

  func numberOfComponents(in pickerView: UIPickerView) -> Int {
    1
  }

  func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
    VideoOutputSizeOptions.list.count
  }

  // MARK: UIPickerViewDelegate

  func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int)
    -> String?
  {
    VideoOutputSizeOptions.list[row].title
  }

  func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
    selectedIndex = row
    valueTextField.text = VideoOutputSizeOptions.list[row].title
  }
}
