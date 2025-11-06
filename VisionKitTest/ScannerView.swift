import SwiftUI
import VisionKit

struct ScannerView: UIViewControllerRepresentable {
    //  呼び出し側が実態を持っている
    //  読み取った文字を上位に伝達する
    @Binding var recognizedText: String

    func makeUIViewController(context: Context) -> DataScannerViewController {
        //  テキスト用の正確なスキャナーの生成
        let scanner = DataScannerViewController(
            recognizedDataTypes: [.text()], // テキストを読み取る
            qualityLevel: .fast,        // 読み取り精度(accurate:正確)
            recognizesMultipleItems: true,  // 複数読み取るか
            isHighFrameRateTrackingEnabled: true,   //  頑張って追いかけるか
            isHighlightingEnabled: true             //  システムハイライトを使用
        )
        
        //  スキャナーのイベント通知のハンドリング
        //  coordinatorはUIKitのイベントをSwiftUIで扱えるようにするラッパー
        scanner.delegate = context.coordinator
        
        //
        try? scanner.startScanning()
        
        return scanner
    }

    func updateUIViewController(_ uiViewController: DataScannerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let parent: ScannerView
        
        init(parent: ScannerView) { self.parent = parent }

        func dataScanner(_ dataScanner: DataScannerViewController,
                         didAdd addedItems: [RecognizedItem],
                         allItems: [RecognizedItem]) {
            
            updateText(from: allItems)
        }

        func dataScanner(_ dataScanner: DataScannerViewController,
                         didUpdate updatedItems: [RecognizedItem],
                         allItems: [RecognizedItem]) {
            updateText(from: allItems)
        }
        
        func dataScanner(_ dataScanner: DataScannerViewController,
                           didRemove removedItems: [RecognizedItem],
                           allItems: [RecognizedItem]) {
              updateText(from: allItems)
          }
        
        private func updateText(from items: [RecognizedItem]){
            DispatchQueue.main.async{
                //  RecognizedItemはテキストとバーコードの可能性があるのでケース分けが必要
                for item in items{
                    switch item{
                    case .text(let textItem):
                        print(textItem.transcript)
                        print("============-")
                    case .barcode(let barcodeItem):
                        print(barcodeItem.payloadStringValue ?? "読み取り失敗")
                    @unknown default:
                        fatalError()
                    }
                }
                //
                self.parent.recognizedText = "認識"
            }
        }
    }
}
