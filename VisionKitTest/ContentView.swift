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
                            ZStack {
                                //  枠線と背景を描画
                                RoundedRectangle(cornerRadius: 6)
                                    //  白い枠線
                                    .stroke(Color.white.opacity(0.9), lineWidth: 2)
                                    //  背景を半透明の黒で塗る
                                    .background(
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color.black.opacity(0.4))
                                    )

                                //  認識したテキストを描画
                                Text(block.text)
                                    .foregroundColor(.white)
                                    .font(.system(size: 20, weight: .semibold))  // 初期フォントサイズ（大きめでOK）
                                    .minimumScaleFactor(0.3)  // 小さくても 30% まで縮む
                                    .lineLimit(nil)  // 行制限なし
                                    .multilineTextAlignment(.center)
                                    .padding(6)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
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
