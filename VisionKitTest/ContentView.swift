import SwiftUI
import VisionKit

// MARK: - メイン画面
struct ContentView: View {
    //  読み取った文字が入ってくる
    @State private var recognizedText = ""

    var body: some View {
        Group {
            if DataScannerViewController.isSupported,
                DataScannerViewController.isAvailable
            {
                ZStack(alignment: .top) {
                    ScannerView(recognizedText: $recognizedText)
                        .ignoresSafeArea()

                    Text(recognizedText.isEmpty ? "文字の上をタップしてみてください" : recognizedText)
                        .font(.title3).bold()
                        .padding(12)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(.top, 24)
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
