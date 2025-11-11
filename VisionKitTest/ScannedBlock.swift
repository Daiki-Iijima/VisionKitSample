import SwiftUI

//  認識した文字列の情報を格納
struct ScanedBlock: Identifiable {
    let id = UUID()  // 個別ID
    let text: String  // 認識した文字列
    let rect: CGRect  // UIKit座標系の矩形
    var isSelected: Bool = false  // 選択状態フラグ
}
