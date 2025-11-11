import SwiftUI
import VisionKit

struct ContentView: View {
    @State private var sccanedblocks: [ScanedBlock] = []

    var body: some View {
        Group {
            if DataScannerViewController.isSupported,
                DataScannerViewController.isAvailable
            {

                ZStack {
                    // ① カメラビュー（後ろ）
                    ScannerView(sccanedblocks: $sccanedblocks)
                        .ignoresSafeArea()

                    // ② 四角とテキストを重ねる
                    GeometryReader { _ in
                        ForEach($sccanedblocks) { $block in
                            ZStack {
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(block.isSelected ? .blue : .white, lineWidth: 2)
                                    .background(
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color.black.opacity(0.4))
                                    )

                                Text(block.text)
                                    .foregroundColor(.white)
                                    .font(.system(size: 20, weight: .semibold))
                                    .minimumScaleFactor(0.3)
                                    .multilineTextAlignment(.center)
                                    .padding(6)
                            }
                            .frame(width: block.rect.width, height: block.rect.height)
                            .position(x: block.rect.midX, y: block.rect.midY)
                        }
                    }
                    .ignoresSafeArea()
                    .allowsHitTesting(false)  // ← GeometryReader にはタップを通さない

                    // ③ 透明のタップ検出レイヤーを前面に置く
                    Color.clear
                        .contentShape(Rectangle())
                        .ignoresSafeArea()
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onEnded { value in
                                    handleTap(at: value.location)
                                }
                        )
                        .ignoresSafeArea()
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

    // タップ位置からブロックを探してトグル
    private func handleTap(at point: CGPoint) {
        for i in sccanedblocks.indices {
            if sccanedblocks[i].rect.contains(point) {
                sccanedblocks[i].isSelected.toggle()
                print("Tapped: \(sccanedblocks[i].text)")
                break
            }
        }
    }
}
