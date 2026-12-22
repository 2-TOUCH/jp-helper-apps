import SwiftUI
import PDFKit
import UniformTypeIdentifiers

@main
struct PDFPageRemoverApp: App {
    @StateObject private var pro = ProStore(productID: "com.twotouch.pdfpageremover.pro")

    var body: some Scene {
        WindowGroup {
            PageRemoverView().environmentObject(pro)
        }
    }
}

struct PageRemoverView: View {
    @EnvironmentObject private var pro: ProStore
    @AppStorage("freeExportsUsed") private var freeExportsUsed = 0

    @State private var doc: PDFDocument?
    @State private var fileName = "document"
    @State private var selection = Set<Int>()
    @State private var revision = 0
    @State private var showPicker = false
    @State private var showPaywall = false
    @State private var showExporter = false
    @State private var exportData: Data?
    @State private var exportName = "edited.pdf"
    @State private var confirmDelete = false
    @State private var errorMessage: String?
    @State private var statusMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if let doc {
                    list(for: doc)
                } else {
                    emptyState
                }
            }
            .navigationTitle("PDF ページ 削除")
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
                        EditButton()
                        Button("保存") {
                            save()
                        }
                        .bold()
                    }
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView(
                    title: "PDF ページ 削除 Pro",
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
            .confirmationDialog(
                "選択した\(selection.count)ページを削除しますか？",
                isPresented: $confirmDelete,
                titleVisibility: .visible
            ) {
                Button("削除", role: .destructive) { deleteSelected() }
                Button("キャンセル", role: .cancel) {}
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.on.doc")
                .font(.system(size: 46))
                .foregroundStyle(Color.accentColor)
            Text("PDF ページ 削除")
                .font(.title.bold())
            Text("不要なページを削除し、並び替えて保存できます。")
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

    private func list(for doc: PDFDocument) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(fileName + ".pdf")
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                Button("別のPDFを選ぶ") {
                    showPicker = true
                }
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

            List {
                ForEach(0..<doc.pageCount, id: \.self) { index in
                    HStack(spacing: 12) {
                        if let page = doc.page(at: index) {
                            Image(uiImage: page.thumbnail(of: CGSize(width: 64, height: 90), for: .mediaBox))
                                .resizable()
                                .scaledToFit()
                                .frame(width: 64, height: 90)
                                .border(Color.secondary.opacity(0.3))
                        }
                        Text("ページ \(index + 1)")
                        Spacer()
                        Image(systemName: selection.contains(index) ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(selection.contains(index) ? Color.accentColor : Color.secondary)
                            .font(.title3)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { toggle(index) }
                }
                .onMove(perform: movePages)
            }
            .id(revision)
            .listStyle(.plain)

            HStack(spacing: 12) {
                Button(role: .destructive) {
                    confirmDelete = true
                } label: {
                    Label("選択ページを削除", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.bordered)
                .disabled(selection.isEmpty || selection.count >= doc.pageCount)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.bar)

            if let errorMessage {
                Text(errorMessage).font(.footnote).foregroundStyle(.red).padding(6)
            }
            if let statusMessage {
                Text(statusMessage).font(.footnote).foregroundStyle(.green).padding(6)
            }
            Text("タップで選択、右上の編集でドラッグ並び替え")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .padding(.bottom, 6)
        }
    }

    private func toggle(_ index: Int) {
        if selection.contains(index) {
            selection.remove(index)
        } else {
            selection.insert(index)
        }
    }

    private func movePages(from source: IndexSet, to destination: Int) {
        guard let doc else { return }
        for index in source.sorted() {
            guard let page = doc.page(at: index) else { continue }
            doc.removePage(at: index)
            let adjusted = destination > index ? destination - 1 : destination
            let target = max(0, min(adjusted, doc.pageCount))
            doc.insert(page, at: target)
        }
        selection.removeAll()
        revision += 1
    }

    private func deleteSelected() {
        guard let doc else { return }
        for index in selection.sorted(by: >) {
            doc.removePage(at: index)
        }
        selection.removeAll()
        revision += 1
        statusMessage = "\(doc.pageCount)ページになりました。"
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
                selection.removeAll()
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
        exportName = fileName + "-edited.pdf"
        showExporter = true
    }
}
