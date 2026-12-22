import SwiftUI
import UIKit

@main
struct ZenKakuHankakuApp: App {
    @StateObject private var pro = ProStore(productID: "com.twotouch.zenkakuhankaku.pro")

    var body: some Scene {
        WindowGroup {
            ZenKakuView().environmentObject(pro)
        }
    }
}

struct ActivityView: UIViewControllerRepresentable {
    let text: String

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [text], applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct ZenKakuView: View {
    @EnvironmentObject private var pro: ProStore
    @AppStorage("freeExportsUsed") private var freeExportsUsed = 0

    @State private var input = ""
    @State private var mode = 0
    @State private var showPaywall = false
    @State private var showShare = false
    @State private var statusMessage: String?

    private var output: String {
        // Apple ships the Fullwidth-Halfwidth transform; the inverse halfwidth ->
        // fullwidth direction is the same transform applied in reverse.
        input.applyingTransform(.fullwidthToHalfwidth, reverse: mode == 1) ?? input
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 8) {
                        Image(systemName: "arrow.left.arrow.right.square")
                            .font(.system(size: 44))
                            .foregroundStyle(Color.accentColor)
                        Text("全角 半角 変換")
                            .font(.largeTitle.bold())
                            .multilineTextAlignment(.center)
                        Text("全角と半角をワンタップで変換。英数字・記号・カナに対応します。")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 8)

                    Picker("変換方向", selection: $mode) {
                        Text("全角 → 半角").tag(0)
                        Text("半角 → 全角").tag(1)
                    }
                    .pickerStyle(.segmented)

                    ZStack(alignment: .topLeading) {
                        TextEditor(text: $input)
                            .font(.body)
                            .frame(minHeight: 170)
                            .padding(4)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemBackground)))
                        if input.isEmpty {
                            Text(mode == 0 ? "全角の文字をここに入力・貼り付け" : "半角の文字をここに入力・貼り付け")
                                .font(.body)
                                .foregroundStyle(.tertiary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 16)
                                .allowsHitTesting(false)
                        }
                    }

                    HStack(spacing: 12) {
                        Button {
                            if let s = UIPasteboard.general.string {
                                input = s
                                statusMessage = nil
                            }
                        } label: {
                            Label("貼り付け", systemImage: "doc.on.clipboard")
                                .font(.subheadline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                        }
                        .buttonStyle(.bordered)
                        Button {
                            input = ""
                            statusMessage = nil
                        } label: {
                            Label("クリア", systemImage: "xmark.circle")
                                .font(.subheadline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                        }
                        .buttonStyle(.bordered)
                        .disabled(input.isEmpty)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("変換結果")
                                .font(.headline)
                            Spacer()
                            Text("\(input.count)文字 → \(output.count)文字")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Text(output.isEmpty ? "（ここに結果が表示されます）" : output)
                            .font(.body)
                            .foregroundStyle(output.isEmpty ? .secondary : .primary)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemBackground)))
                    }

                    HStack(spacing: 12) {
                        Button {
                            copyOutput()
                        } label: {
                            Label("コピー", systemImage: "doc.on.doc")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(output.isEmpty)

                        Button {
                            shareOutput()
                        } label: {
                            Label("共有", systemImage: "square.and.arrow.up")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        }
                        .buttonStyle(.bordered)
                        .disabled(output.isEmpty)
                    }

                    if let statusMessage {
                        Text(statusMessage)
                            .font(.footnote)
                            .foregroundStyle(.green)
                            .multilineTextAlignment(.center)
                    }

                    Text("対応: 全角英数字・記号・スペース・全角カナ ↔ 半角英数字・記号・スペース・半角カナ（濁点・半濁点の合成にも対応）")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(22)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showPaywall = true
                    } label: {
                        Image(systemName: "crown")
                    }
                    .accessibilityLabel("Pro")
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView(
                    title: "全角 半角 変換 Pro",
                    features: [
                        "コピー・共有の回数制限なし",
                        "広告なし・端末内だけで処理",
                        "今後の機能も追加費用なし",
                    ]
                )
                .environmentObject(pro)
            }
            .sheet(isPresented: $showShare) {
                ActivityView(text: output)
            }
        }
    }

    private func allowedExport() -> Bool {
        if !pro.isPro && freeExportsUsed >= 1 {
            showPaywall = true
            return false
        }
        if !pro.isPro { freeExportsUsed += 1 }
        return true
    }

    private func copyOutput() {
        guard !output.isEmpty else { return }
        guard allowedExport() else { return }
        UIPasteboard.general.string = output
        statusMessage = "変換結果をコピーしました。"
    }

    private func shareOutput() {
        guard !output.isEmpty else { return }
        guard allowedExport() else { return }
        showShare = true
    }
}
