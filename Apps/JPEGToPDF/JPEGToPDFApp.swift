import SwiftUI
import PDFKit
import UIKit
import UniformTypeIdentifiers

@main
struct JPEGToPDFApp: App {
    @StateObject private var pro = ProStore(productID: "com.twotouch.jpegpdfconvert.pro")

    var body: some Scene {
        WindowGroup {
            JPEGView().environmentObject(pro)
        }
    }
}

struct JPEGView: View {
    @EnvironmentObject private var pro: ProStore
    @AppStorage("freeExportsUsed") private var freeExportsUsed = 0

    @State private var images: [UIImage] = []
    @State private var names: [String] = []
    @State private var errorMessage: String?
    @State private var statusMessage: String?
    @State private var showPicker = false
    @State private var showPaywall = false
    @State private var showExporter = false
    @State private var exportData: Data?
    @State private var exportName = "images.pdf"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 8) {
                        Image(systemName: "doc.on.doc.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(Color.accentColor)
                        Text("JPEG PDF 変換")
                            .font(.largeTitle.bold())
                            .multilineTextAlignment(.center)
                        Text("JPEG画像をまとめてPDFに変換。すべて端末内で処理します。")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 8)

                    if images.isEmpty {
                        Button {
                            showPicker = true
                        } label: {
                            Label("JPEG画像を選ぶ", systemImage: "photo.on.rectangle.angled")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    } else {
                        VStack(spacing: 10) {
                            ForEach(images.indices, id: \.self) { i in
                                HStack(spacing: 12) {
                                    Image(uiImage: images[i])
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 56, height: 56)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                    Text(i < names.count ? names[i] : "画像 \(i + 1)")
                                        .font(.subheadline)
                                        .lineLimit(1)
                                    Spacer()
                                    Text("\(i + 1)ページ目")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Button(role: .destructive) {
                                        images.remove(at: i)
                                        if i < names.count { names.remove(at: i) }
                                    } label: {
                                        Image(systemName: "trash")
                                    }
                                    .accessibilityLabel("削除")
                                }
                                .padding(10)
                                .background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.12)))
                            }
                        }
                        Button {
                            showPicker = true
                        } label: {
                            Label("画像を追加", systemImage: "plus")
                                .font(.subheadline)
                        }
                        Button {
                            save()
                        } label: {
                            Label("PDFを作成して保存", systemImage: "square.and.arrow.down")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        }
                        .buttonStyle(.borderedProminent)
                    }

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
                    title: "JPEG PDF 変換 Pro",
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
                allowsMultipleSelection: true
            ) { result in
                handlePick(result)
            }
            .fileExporter(
                isPresented: $showExporter,
                document: exportData.map { DataFileDocument(data: $0) },
                contentType: .pdf,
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

    private func handlePick(_ result: Result<[URL], Error>) {
        switch result {
        case .failure(let error):
            errorMessage = error.localizedDescription
        case .success(let urls):
            for url in urls {
                let scoped = url.startAccessingSecurityScopedResource()
                defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                do {
                    let data = try Data(contentsOf: url)
                    guard let image = UIImage(data: data) else {
                        errorMessage = "画像を読み込めませんでした: \(url.lastPathComponent)"
                        continue
                    }
                    images.append(image)
                    names.append(url.lastPathComponent)
                    errorMessage = nil
                    statusMessage = nil
                } catch {
                    errorMessage = "ファイルを読み込めませんでした: \(error.localizedDescription)"
                }
            }
        }
    }

    private func save() {
        guard !images.isEmpty else { return }
        if !pro.isPro && freeExportsUsed >= 1 {
            showPaywall = true
            return
        }
        let doc = PDFDocument()
        for image in images {
            if let page = PDFPage(image: image) {
                doc.insert(page, at: doc.pageCount)
            }
        }
        guard let data = doc.dataRepresentation() else {
            errorMessage = "PDFを作成できませんでした。"
            return
        }
        exportData = data
        exportName = "images.pdf"
        showExporter = true
    }
}
