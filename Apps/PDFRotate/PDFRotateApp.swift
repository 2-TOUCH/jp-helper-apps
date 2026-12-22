import SwiftUI
import PDFKit
import UniformTypeIdentifiers

@main
struct PDFRotateApp: App {
    @StateObject private var pro = ProStore(productID: "com.twotouch.pdfrotate.pro")

    var body: some Scene {
        WindowGroup {
            PDFRotateView().environmentObject(pro)
        }
    }
}

struct PDFRotateView: View {
    @EnvironmentObject private var pro: ProStore
    @AppStorage("freeExportsUsed") private var freeExportsUsed = 0

    @State private var doc: PDFDocument?
    @State private var fileName = "document"
    @State private var revision = 0
    @State private var showPicker = false
    @State private var showPaywall = false
    @State private var showExporter = false
    @State private var exportData: Data?
    @State private var exportName = "rotated.pdf"
    @State private var errorMessage: String?
    @State private var statusMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if let doc {
                    pageList(for: doc)
                } else {
                    emptyState
                }
            }
            .navigationTitle("PDF 回転")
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
                    if doc != nil {
                        Button("保存") { save() }
                            .bold()
                    }
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView(
                    title: "PDF 回転 Pro",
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
            Image(systemName: "arrow.triangle.2.circlepath")
                .font(.system(size: 46))
                .foregroundStyle(Color.accentColor)
            Text("PDF 回転")
                .font(.title.bold())
            Text("PDFのページを90度ずつ回転して、向きを整えて保存できます。")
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

    private func pageList(for doc: PDFDocument) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(fileName + ".pdf")
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                Button("別のPDFを選ぶ") { showPicker = true }
                    .font(.footnote)
                Text("\(doc.pageCount)ページ")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)

            if doc.isLocked {
                Text("このPDFはパスワードで保護されています。先に解除してください。")
                    .font(.footnote)
                    .foregroundStyle(.orange)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 6)
            }

            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(0..<doc.pageCount, id: \.self) { index in
                        if let page = doc.page(at: index) {
                            HStack(spacing: 12) {
                                Image(uiImage: page.thumbnail(of: CGSize(width: 90, height: 120), for: .mediaBox))
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 90, height: 120)
                                    .border(Color.secondary.opacity(0.3))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("ページ \(index + 1)")
                                        .font(.subheadline)
                                    Text("向き: \(rotationLabel(page.rotation))")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    HStack(spacing: 10) {
                                        Button {
                                            rotate(page, by: 90)
                                        } label: {
                                            Label("右に90°", systemImage: "rotate.right")
                                                .font(.caption)
                                        }
                                        .buttonStyle(.bordered)
                                        Button {
                                            rotate(page, by: -90)
                                        } label: {
                                            Label("左に90°", systemImage: "rotate.left")
                                                .font(.caption)
                                        }
                                        .buttonStyle(.bordered)
                                    }
                                }
                                Spacer()
                            }
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.1)))
                        }
                    }
                }
                .id(revision)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }

            VStack(spacing: 6) {
                HStack(spacing: 12) {
                    Button {
                        rotateAll(doc, by: -90)
                    } label: {
                        Label("全ページ左に90°", systemImage: "rotate.left")
                            .font(.footnote)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.bordered)
                    Button {
                        rotateAll(doc, by: 90)
                    } label: {
                        Label("全ページ右に90°", systemImage: "rotate.right")
                            .font(.footnote)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.bordered)
                }
                if let errorMessage {
                    Text(errorMessage).font(.footnote).foregroundStyle(.red)
                }
                if let statusMessage {
                    Text(statusMessage).font(.footnote).foregroundStyle(.green)
                }
                Text("ページごとに回転して、右上の保存で書き出します")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 6)
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
            .background(.bar)
        }
    }

    private func rotationLabel(_ rotation: Int) -> String {
        let normalized = ((rotation % 360) + 360) % 360
        switch normalized {
        case 90: return "右90°"
        case 180: return "180°"
        case 270: return "左90°"
        default: return "0°"
        }
    }

    private func rotate(_ page: PDFPage, by degrees: Int) {
        page.rotation = ((page.rotation + degrees) % 360 + 360) % 360
        statusMessage = nil
        revision += 1
    }

    private func rotateAll(_ doc: PDFDocument, by degrees: Int) {
        for index in 0..<doc.pageCount {
            if let page = doc.page(at: index) {
                page.rotation = ((page.rotation + degrees) % 360 + 360) % 360
            }
        }
        statusMessage = nil
        revision += 1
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
                revision += 1
            } catch {
                errorMessage = "ファイルを読み込めませんでした: \(error.localizedDescription)"
            }
        }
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
        guard let data = doc.dataRepresentation() else {
            errorMessage = "保存データを作成できませんでした。"
            return
        }
        exportData = data
        exportName = fileName + "-rotated.pdf"
        showExporter = true
    }
}
