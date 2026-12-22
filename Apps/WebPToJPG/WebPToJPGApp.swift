import SwiftUI
import UIKit
import UniformTypeIdentifiers

@main
struct WebPToJPGApp: App {
    @StateObject private var pro = ProStore(productID: "com.twotouch.webptojpg.pro")

    var body: some Scene {
        WindowGroup {
            WebPView().environmentObject(pro)
        }
    }
}

struct WebPView: View {
    @EnvironmentObject private var pro: ProStore
    @AppStorage("freeExportsUsed") private var freeExportsUsed = 0

    @State private var sourceName = ""
    @State private var preview: UIImage?
    @State private var jpegData: Data?
    @State private var errorMessage: String?
    @State private var showPicker = false
    @State private var showPaywall = false
    @State private var showExporter = false
    @State private var exportName = "converted.jpg"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 8) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 44))
                            .foregroundStyle(Color.accentColor)
                        Text("webp JPG 変換")
                            .font(.largeTitle.bold())
                            .multilineTextAlignment(.center)
                        Text("WebP画像を選んで、JPGとして保存。すべて端末内で処理します。")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 8)

                    if let preview {
                        Image(uiImage: preview)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 320)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        Text(sourceName)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        if jpegData != nil {
                            Button {
                                save()
                            } label: {
                                Label("JPGとして保存", systemImage: "square.and.arrow.down")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        Button("別の画像を選ぶ") {
                            showPicker = true
                        }
                        .buttonStyle(.bordered)
                    } else {
                        Button {
                            showPicker = true
                        } label: {
                            Label("WebP画像を選ぶ", systemImage: "folder")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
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
                    title: "webp JPG 変換 Pro",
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
                allowedContentTypes: [.image, .data],
                allowsMultipleSelection: false
            ) { result in
                handlePick(result)
            }
            .fileExporter(
                isPresented: $showExporter,
                document: jpegData.map { DataFileDocument(data: $0) },
                contentType: .jpeg,
                defaultFilename: exportName
            ) { result in
                switch result {
                case .success:
                    if !pro.isPro { freeExportsUsed += 1 }
                case .failure(let error):
                    errorMessage = "保存に失敗しました: \(error.localizedDescription)"
                }
            }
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
                    errorMessage = "画像を読み込めませんでした。WebPまたは一般的な画像ファイルを選んでください。"
                    return
                }
                guard let jpg = image.jpegData(compressionQuality: 0.9) else {
                    errorMessage = "JPGに変換できませんでした。"
                    return
                }
                preview = image
                jpegData = jpg
                sourceName = url.lastPathComponent
                exportName = url.deletingPathExtension().lastPathComponent + ".jpg"
                errorMessage = nil
            } catch {
                errorMessage = "ファイルを読み込めませんでした: \(error.localizedDescription)"
            }
        }
    }

    private func save() {
        guard jpegData != nil else { return }
        if !pro.isPro && freeExportsUsed >= 1 {
            showPaywall = true
            return
        }
        showExporter = true
    }
}
