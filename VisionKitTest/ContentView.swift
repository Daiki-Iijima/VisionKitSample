import SwiftUI
import VisionKit

// MARK: - メイン画面
struct ContentView: View {
    //  読み取った文字のブロックごとの情報を格納
    @State private var sccanedblocks: [ScanedBlock] = []

    var body: some View {
        Group {
            if DataScannerViewController.isSupported,
                DataScannerViewController.isAvailable
            {
                ZStack(alignment: .top) {
                    //  文字列認識カメラView
                    ScannerView(sccanedblocks: $sccanedblocks)
                        .ignoresSafeArea()

                    //  自前の薄四角形をオーバーレイ
                    GeometryReader { _ in
                        ForEach(sccanedblocks) { block in
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(Color.white.opacity(0.9), lineWidth: 2)
                                .frame(width: block.rect.width, height: block.rect.height)
                                .position(x: block.rect.midX, y: block.rect.midY)
                        }
                    }
                    .ignoresSafeArea()
                    //.allowsHitTesting(true)  // タップできるように
                }
            } else {
                VStack(spacing: 8) {
                    Text("このデバイスではライブスキャンを利用できません。")
                    Text("実機(iOS/iPadOS 16+)・カメラ権限をご確認ください。")
                        .foregroundStyle(.secondary)
                }
                .padding()
            }
        }
    }
}
