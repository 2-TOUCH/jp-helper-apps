import SwiftUI
import PDFKit
import UIKit
import UniformTypeIdentifiers

@main
struct PDFPageNumbersApp: App {
    @StateObject private var pro = ProStore(productID: "com.twotouch.pdfpagenumbers.pro")

    var body: some Scene {
        WindowGroup {
            PageNumbersView().environmentObject(pro)
        }
    }
}

struct PageNumbersView: View {
    @EnvironmentObject private var pro: ProStore
    @AppStorage("freeExportsUsed") private var freeExportsUsed = 0

    @State private var source = PDFDocument?
    @State private var fileName = "document"
    @State private var startNumber = 1
    @State private var formatIndex = 0
    @State private var positionIndex = 0
    @State private var showPicker = false
    @State private var showPaywall = false
    @State private var showExporter = false
    @State private var exportData: Data?
    @State private var exportName = "numbered.pdf"
    @State private var errorMessage: String?
    @State private var statusMessage: String?

    private let formats = ["1", "1 / 5", "- 1 -"]
    private let positions = ["下中央", "下右", "上右"]

    var body: some View {
        NavigationStack {
            Group {
                if let source {
                    options(for: source)
                } else {
                    emptyState
                }
            }
            .navigationTitle("PDF ページ番号")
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
                ToolbarItemGroup(placement: .topBarTrailing) {
                    if source != nil {
                        Button("保存") { save() }
                            .bold()
                    }
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView(
                    title: "PDF ページ番号 Pro",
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
            Image(systemName: "number.circle")
                .font(.system(size: 46))
                .foregroundStyle(Color.accentColor)
            Text("PDF ページ番号")
                .font(.title.bold())
            Text("PDFの全ページに、連番のページ番号をまとめて付けられます。")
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

    private func options(for doc: PDFDocument) -> some View {
        Form {
            Section("ファイル") {
                HStack {
                    Text(fileName + ".pdf").lineLimit(1)
                    Spacer()
                    Text("\(doc.pageCount)ページ")
                        .foregroundStyle(.secondary)
                }
                Button("別のPDFを選ぶ") { showPicker = true }
            }

            if doc.isLocked {
                Section {
                    Text("このPDFはパスワードで保護されています。先に解除してください。")
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }
            }

            Section("番号の設定") {
                Stepper("開始番号: \(startNumber)", value: $startNumber, in: 1...9999)
                Picker("形式", selection: $formatIndex) {
                    ForEach(formats.indices, id: \.self) { i in
                        Text(formats[i]).tag(i)
                    }
                }
                Picker("位置", selection: $positionIndex) {
                    ForEach(positions.indices, id: \.self) { i in
                        Text(positions[i]).tag(i)
                    }
                }
            }

            Section("プレビュー") {
                if let page = doc.page(at: 0) {
                    HStack {
                        Spacer()
                        Image(uiImage: previewImage(for: page, doc: doc))
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 260)
                            .border(Color.secondary.opacity(0.3))
                        Spacer()
                    }
                    Text("1ページ目のイメージ（番号「\(numberText(index: 0, total: doc.pageCount))」）")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if let errorMessage {
                Section {
                    Text(errorMessage).font(.footnote).foregroundStyle(.red)
                }
            }
            if let statusMessage {
                Section {
                    Text(statusMessage).font(.footnote).foregroundStyle(.green)
                }
            }
        }
    }

    private func numberText(index: Int, total: Int) -> String {
        let n = startNumber + index
        switch formatIndex {
        case 1: return "\(n) / \(total)"
        case 2: return "- \(n) -"
        default: return "\(n)"
        }
    }

    private func annotationRect(for page: PDFPage, text: String) -> CGRect {
        let box = page.bounds(for: .mediaBox)
        let width: CGFloat = 140
        let height: CGFloat = 22
        switch positionIndex {
        case 1:
            return CGRect(x: box.maxX - width - 18, y: box.minY + 18, width: width, height: height)
        case 2:
            return CGRect(x: box.maxX - width - 18, y: box.maxY - height - 18, width: width, height: height)
        default:
            return CGRect(x: box.midX - width / 2, y: box.minY + 18, width: width, height: height)
        }
    }

    private func addNumber(_ text: String, to page: PDFPage) {
        let rect = annotationRect(for: page, text: text)
        let annotation = PDFAnnotation(bounds: rect, forType: .freeText, withProperties: nil)
        annotation.contents = text
        annotation.font = UIFont.systemFont(ofSize: 11)
        annotation.fontColor = UIColor.black
        annotation.color = UIColor.clear
        page.addAnnotation(annotation)
    }

    private func previewImage(for page: PDFPage, doc: PDFDocument) -> UIImage {
        guard let copy = PDFDocument(data: doc.dataRepresentation()) else {
            return page.thumbnail(of: CGSize(width: 200, height: 280), for: .mediaBox)
        }
        guard let copyPage = copy.page(at: 0) else {
            return page.thumbnail(of: CGSize(width: 200, height: 280), for: .mediaBox)
        }
        addNumber(numberText(index: 0, total: doc.pageCount), to: copyPage)
        return copyPage.thumbnail(of: CGSize(width: 400, height: 560), for: .mediaBox)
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
                source = document
                fileName = url.deletingPathExtension().lastPathComponent
                errorMessage = nil
                statusMessage = nil
            } catch {
                errorMessage = "ファイルを読み込めませんでした: \(error.localizedDescription)"
            }
        }
    }

    private func save() {
        guard let source, source.pageCount > 0 else { return }
        if source.isLocked {
            errorMessage = "パスワード付きPDFは保存できません。"
            return
        }
        if !pro.isPro && freeExportsUsed >= 1 {
            showPaywall = true
            return
        }
        guard let original = source.dataRepresentation(), let copy = PDFDocument(data: original) else {
            errorMessage = "保存データを作成できませんでした。"
            return
        }
        let total = copy.pageCount
        for index in 0..<total {
            if let page = copy.page(at: index) {
                addNumber(numberText(index: index, total: total), to: page)
            }
        }
        guard let data = copy.dataRepresentation() else {
            errorMessage = "保存データを作成できませんでした。"
            return
        }
        exportData = data
        exportName = fileName + "-numbered.pdf"
        showExporter = true
    }
}
