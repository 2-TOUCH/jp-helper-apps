import SwiftUI
import UIKit
import UniformTypeIdentifiers

@main
struct ImageMirrorApp: App {
    @StateObject private var pro = ProStore(productID: "com.twotouch.imagemirror.pro")

    var body: some Scene {
        WindowGroup {
            ImageMirrorView().environmentObject(pro)
        }
    }
}

struct ImageMirrorView: View {
    @EnvironmentObject private var pro: ProStore
    @AppStorage("freeExportsUsed") private var freeExportsUsed = 0

    @State private var original: UIImage?
    @State private var fileName = "image"
    @State private var showPreview = false
    @State private var showPicker = false
    @State private var showPaywall = false
    @State private var showExporter = false
    @State private var exportData: Data?
    @State private var exportName = "mirrored.png"
    @State private var errorMessage: String?
    @State private var statusMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    VStack(spacing: 8) {
                        Image(systemName: "arrow.left.arrow.right")
                            .font(.system(size: 44))
                            .foregroundStyle(Color.accentColor)
                        Text("画像 左右反転")
                            .font(.largeTitle.bold())
                            .multilineTextAlignment(.center)
                        Text("画像を左右（鏡）反転して、PNGで保存できます。端末内だけで処理します。")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 8)

                    if original != nil {
                        Picker("表示", selection: $showPreview) {
                            Text("元の画像").tag(false)
                            Text("左右反転").tag(true)
                        }
                        .pickerStyle(.segmented)

                        if let previewImage {
                            Image(uiImage: previewImage)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 320)
                                .border(Color.secondary.opacity(0.3))
                            Text(showPreview ? "左右反転したプレビュー" : "元の画像")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        Button {
                            save()
                        } label: {
                            Label("反転して保存", systemImage: "square.and.arrow.down")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        }
                        .buttonStyle(.borderedProminent)
                    }

                    Button {
                        showPicker = true
                    } label: {
                        Label(original == nil ? "画像を選ぶ" : "別の画像を選ぶ", systemImage: "photo.on.rectangle.angled")
                            .font(original == nil ? .headline : .subheadline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, original == nil ? 16 : 8)
                    }
                    .buttonStyle(.borderedProminent)

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                    }
                    if let statusMessage {
                        Text(statusMessage)
                            .font(.footnote)
                            .foregroundStyle(.green)
                            .multilineTextAlignment(.center)
                    }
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
                    title: "画像 左右反転 Pro",
                    features: [
                        "保存回数の制限なし",
                        "広告なし・端末内だけで処理",
                        "今後の機能も追加費用なし",
                    ]
                )
                .environmentObject(pro)
            }
            .fileImporter(
                isPresented: $showPicker,
                allowedContentTypes: [.image],
                allowsMultipleSelection: false
            ) { result in
                handlePick(result)
            }
            .fileExporter(
                isPresented: $showExporter,
                document: exportData.map { DataFileDocument(data: $0) },
                contentType: .png,
                defaultFilename: exportName
            ) { result in
                switch result {
                case .success:
                    if !pro.isPro { freeExportsUsed += 1 }
                    statusMessage = "保存しました。"
                case .failure(let error):
                    errorMessage = "保存に失敗しました: \(error.localizedDescription)"
                }
            }
        }
    }

    private var previewImage: UIImage? {
        guard let original else { return nil }
        return showPreview ? mirrored(original) : original
    }

    private func mirrored(_ image: UIImage) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = image.scale
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: image.size, format: format)
        return renderer.image { ctx in
            let cg = ctx.cgContext
            let rect = CGRect(origin: .zero, size: image.size)
            cg.translateBy(x: rect.width, y: 0)
            cg.scaleBy(x: -1, y: 1)
            image.draw(in: rect)
        }
    }

    private func handlePick(_ result: Result<[URL], Error>) {
        switch result {
        case .failure(let error):
            errorMessage = error.localizedDescription
        case .success(let urls):
            guard let url = urls.first else { return }
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            do {
                let data = try Data(contentsOf: url)
                guard let image = UIImage(data: data) else {
                    errorMessage = "画像を読み込めませんでした。"
                    return
                }
                original = image
                fileName = url.deletingPathExtension().lastPathComponent
                showPreview = true
                errorMessage = nil
                statusMessage = nil
            } catch {
                errorMessage = "ファイルを読み込めませんでした: \(error.localizedDescription)"
            }
        }
    }

    private func save() {
        guard let original else { return }
        if !pro.isPro && freeExportsUsed >= 1 {
            showPaywall = true
            return
        }
        guard let data = mirrored(original).pngData() else {
            errorMessage = "画像を書き出せませんでした。"
            return
        }
        exportData = data
        exportName = fileName + "-mirrored.png"
        showExporter = true
    }
}
