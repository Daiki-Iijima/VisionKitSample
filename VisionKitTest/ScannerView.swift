import SwiftUI
import VisionKit

struct ScannerView: UIViewControllerRepresentable {
    //  呼び出し側が実態を持っている
    //  読み取った文字ブロック情報を上位に伝達する
    @Binding var sccanedblocks: [ScanedBlock]

    func makeUIViewController(context: Context) -> DataScannerViewController {
        //  テキスト用の正確なスキャナーの生成
        let scanner = DataScannerViewController(
            recognizedDataTypes: [.text()],  // テキストを読み取る
            qualityLevel: .fast,  // 読み取り精度(accurate:正確)
            recognizesMultipleItems: true,  // 複数読み取るか
            isHighFrameRateTrackingEnabled: true,  //  頑張って追いかけるか
            isHighlightingEnabled: false  //  システムハイライトを使わない
        )

        //  スキャナーのイベント通知のハンドリング
        //  coordinatorはUIKitのイベントをSwiftUIで扱えるようにするラッパー
        scanner.delegate = context.coordinator

        //
        try? scanner.startScanning()

        context.coordinator.scanner = scanner

        return scanner
    }

    func updateUIViewController(_ uiViewController: DataScannerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let parent: ScannerView
        weak var scanner: DataScannerViewController?

        init(parent: ScannerView) { self.parent = parent }

        func dataScanner(
            _ dataScanner: DataScannerViewController,
            didAdd addedItems: [RecognizedItem],
            allItems: [RecognizedItem]
        ) {

            rebuildBlocks(from: allItems)
        }

        func dataScanner(
            _ dataScanner: DataScannerViewController,
            didUpdate updatedItems: [RecognizedItem],
            allItems: [RecognizedItem]
        ) {
            rebuildBlocks(from: allItems)
        }

        func dataScanner(
            _ dataScanner: DataScannerViewController,
            didRemove removedItems: [RecognizedItem],
            allItems: [RecognizedItem]
        ) {
            rebuildBlocks(from: allItems)
        }

        private func rebuildBlocks(from items: [RecognizedItem]) {

            let blocks: [ScanedBlock] = items.compactMap { item in

                //  itemのタイプがテキスト以外の場合は捨てる
                guard case .text(let t) = item else { return nil }

                //  RecognizedItem.Boundsは4隅の点を持っている
                let b = t.bounds

                //  幅と高さを計算
                let width = abs(b.topRight.x - b.topLeft.x)
                let height = abs(b.bottomLeft.y - b.topLeft.y)

                let rect = CGRect(
                    x: b.topLeft.x,
                    y: b.topLeft.y,
                    width: width,
                    height: height
                )

                return ScanedBlock(text: t.transcript, rect: rect)
            }

            DispatchQueue.main.async {
                self.parent.sccanedblocks = blocks
            }
        }

        private func updateText(from items: [RecognizedItem]) {
            DispatchQueue.main.async {
                //  RecognizedItemはテキストとバーコードの可能性があるのでケース分けが必要
                for item in items {
                    switch item {
                    case .text(let textItem):
                        let lineBreakCount = textItem.transcript.filter { $0 == "\n" }.count
                        print("改行の数: \(lineBreakCount), 内容: \(textItem.transcript)")
                    case .barcode(let barcodeItem):
                        print(barcodeItem.payloadStringValue ?? "読み取り失敗")
                    @unknown default:
                        fatalError()
                    }
                }

            }
        }
    }
}
