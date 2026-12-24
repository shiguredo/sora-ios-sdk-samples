import Sora
import UIKit

/// カメラの解像度選択肢です。
private enum CameraResolutionOptions {
  /// `CameraSettings.Resolution` の全 case と対応する解像度です。
  static let list: [(title: String, value: CameraSettings.Resolution)] = [
    ("qvga240p (320x240)", .qvga240p),
    ("vga480p (640x480)", .vga480p),
    ("qhd540p (960x540)", .qhd540p),
    ("hd720p (1280x720)", .hd720p),
    ("hd1080p (1920x1080)", .hd1080p),
    ("uhd2160p (3840x2160)", .uhd2160p),
    ("uhd3024p (4032x3024)", .uhd3024p),
  ]

  /// 既定値は SDK の既定値と同じ hd720p です。
  static let defaultIndex = list.firstIndex { $0.value == .hd720p } ?? 0
}

/// カメラの解像度設定用の UITableViewCell です。
class CameraResolutionPickerTableViewCell: UITableViewCell, UIPickerViewDelegate,
  UIPickerViewDataSource
{
  @IBOutlet weak var titleLabel: UILabel!
  @IBOutlet weak var valueTextField: UITextField!

  private let pickerView = UIPickerView()
  private var selectedIndex = CameraResolutionOptions.defaultIndex

  /// 選択されているカメラの解像度を返します。
  var selectedResolution: CameraSettings.Resolution {
    CameraResolutionOptions.list[selectedIndex].value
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
    valueTextField.text = CameraResolutionOptions.list[selectedIndex].title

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
    CameraResolutionOptions.list.count
  }

  // MARK: UIPickerViewDelegate

  func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int)
    -> String?
  {
    CameraResolutionOptions.list[row].title
  }

  func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
    selectedIndex = row
    valueTextField.text = CameraResolutionOptions.list[row].title
  }
}
