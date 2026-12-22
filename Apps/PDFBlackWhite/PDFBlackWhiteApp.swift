import SwiftUI
import PDFKit
import CoreImage
import UniformTypeIdentifiers

@main
struct PDFBlackWhiteApp: App {
    @StateObject private var pro = ProStore(productID: "com.twotouch.pdfblackwhite.pro")

    var body: some Scene {
        WindowGroup {
            BlackWhiteView().environmentObject(pro)
        }
    }
}

struct BlackWhiteView: View {
    @EnvironmentObject private var pro: ProStore
    @AppStorage("freeExportsUsed") private var freeExportsUsed = 0

    @State private var doc: PDFDocument?
    @State private var fileName = "document"
    @State private var preview: UIImage?
    @State private var showPicker = false
    @State private var showPaywall = false
    @State private var showExporter = false
    @State private var exportData: Data?
    @State private var exportName = "bw.pdf"
    @State private var errorMessage: String?
    @State private var statusMessage: String?
    @State private var working = false

    var body: some View {
        NavigationStack {
            Group {
                if let doc {
                    loaded(for: doc)
                } else {
                    emptyState
                }
            }
            .navigationTitle("PDF 白黒")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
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
                    title: "PDF 白黒 Pro",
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
                allowedContentTypes: [.pdf],
                allowsMultipleSelection: false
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

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "circle.lefthalf.filled")
                .font(.system(size: 46))
                .foregroundStyle(Color.accentColor)
            Text("PDF 白黒")
                .font(.title.bold())
            Text("カラーPDFを白黒（グレースケール）に変換。印刷やコピー代の節約に。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button {
                showPicker = true
            } label: {
                Label("PDFを選ぶ", systemImage: "doc.badge.plus")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.horizontal, 40)
            if let errorMessage {
                Text(errorMessage).font(.footnote).foregroundStyle(.red).multilineTextAlignment(.center)
            }
        }
        .padding(22)
    }

    private func loaded(for doc: PDFDocument) -> some View {
        VStack(spacing: 14) {
            HStack {
                Text(fileName + ".pdf").font(.headline).lineLimit(1)
                Spacer()
                Button("別のPDFを選ぶ") { showPicker = true }
                    .font(.footnote)
                Text("\(doc.pageCount)ページ")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)

            if doc.isLocked {
                Text("このPDFはパスワードで保護されています。先に解除してください。")
                    .font(.footnote)
                    .foregroundStyle(.orange)
                    .padding(.horizontal, 16)
            }

            if let preview {
                Image(uiImage: preview)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 360)
                    .border(Color.secondary.opacity(0.3))
                    .padding(.horizontal, 20)
                Text("1ページ目のプレビュー（白黒変換後）")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            if let errorMessage {
                Text(errorMessage).font(.footnote).foregroundStyle(.red)
            }
            if let statusMessage {
                Text(statusMessage).font(.footnote).foregroundStyle(.green)
            }

            Button {
                save()
            } label: {
                Label(working ? "変換中…" : "白黒にして保存", systemImage: "square.and.arrow.down")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .disabled(working || doc.isLocked)
            .padding(.horizontal, 20)
            .padding(.bottom, 10)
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
                guard let document = PDFDocument(data: data) else {
                    errorMessage = "PDFを読み込めませんでした。"
                    return
                }
                doc = document
                fileName = url.deletingPathExtension().lastPathComponent
                errorMessage = nil
                statusMessage = nil
                preview = document.page(at: 0).flatMap { grayscale(renderPage($0, scale: 1.5)) }
            } catch {
                errorMessage = "ファイルを読み込めませんでした: \(error.localizedDescription)"
            }
        }
    }

    private func renderPage(_ page: PDFPage, scale: CGFloat) -> UIImage? {
        let box = page.bounds(for: .mediaBox)
        guard box.width > 0, box.height > 0 else { return nil }
        let size = CGSize(width: box.width * scale, height: box.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { ctx in
            let cg = ctx.cgContext
            cg.setFillColor(UIColor.white.cgColor)
            cg.fill(CGRect(origin: .zero, size: size))
            cg.saveGState()
            cg.scaleBy(x: scale, y: scale)
            page.draw(with: .mediaBox, to: cg)
            cg.restoreGState()
        }
    }

    private func grayscale(_ image: UIImage?) -> UIImage? {
        guard let image else { return nil }
        guard let ci = CIImage(image: image) else { return image }
        guard let filter = CIFilter(name: "CIColorControls") else { return image }
        filter.setValue(ci, forKey: kCIInputImageKey)
        filter.setValue(0.0, forKey: kCIInputSaturationKey)
        filter.setValue(0.05, forKey: kCIInputContrastKey)
        guard let output = filter.outputImage else { return image }
        let context = CIContext()
        guard let cg = context.createCGImage(output, from: ci.extent) else { return image }
        return UIImage(cgImage: cg)
    }

    private func save() {
        guard let doc, doc.pageCount > 0 else { return }
        if doc.isLocked {
            errorMessage = "パスワード付きPDFは保存できません。"
            return
        }
        if !pro.isPro && freeExportsUsed >= 1 {
            showPaywall = true
            return
        }
        working = true
        errorMessage = nil
        statusMessage = nil
        let copy = doc
        DispatchQueue.main.async {
            let out = PDFDocument()
            for index in 0..<copy.pageCount {
                guard let page = copy.page(at: index) else { continue }
                let rendered = renderPage(page, scale: 2.0)
                guard let gray = grayscale(rendered) else { continue }
                if let newPage = PDFPage(image: gray) {
                    out.insert(newPage, at: out.pageCount)
                }
            }
            working = false
            guard out.pageCount > 0, let data = out.dataRepresentation() else {
                errorMessage = "PDFを作成できませんでした。"
                return
            }
            exportData = data
            exportName = fileName + "-bw.pdf"
            showExporter = true
        }
    }
}
