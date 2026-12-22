import SwiftUI
import PDFKit
import UIKit
import UniformTypeIdentifiers

struct ScriptItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var body: String
    var updatedAt: Date = Date()
}

/// Local script library persisted as JSON in Application Support.
final class ScriptStore: ObservableObject {
    @Published var scripts: [ScriptItem] = []
    private let fileURL: URL

    init() {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let folder = base.appendingPathComponent("Teleprompter", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        fileURL = folder.appendingPathComponent("scripts.json")
        load()
    }

    func load() {
        if let data = try? Data(contentsOf: fileURL),
           let items = try? JSONDecoder().decode([ScriptItem].self, from: data) {
            scripts = items
        }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(scripts) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }

    @discardableResult
    func add(title: String, body: String) -> ScriptItem {
        let item = ScriptItem(title: title, body: body)
        scripts.insert(item, at: 0)
        persist()
        return item
    }

    func update(_ item: ScriptItem) {
        guard let idx = scripts.firstIndex(where: { $0.id == item.id }) else { return }
        var copy = item
        copy.updatedAt = Date()
        scripts[idx] = copy
        persist()
    }

    func delete(ids: Set<UUID>) {
        scripts.removeAll { ids.contains($0.id) }
        persist()
    }
}

extension ScriptItem {
    /// Section starts (character offsets into `body`) used for notecards / segments.
    var segmentStarts: [Int] {
        var starts: [Int] = []
        let ns = body as NSString
        var location = 0
        let length = ns.length
        while location < length {
            starts.append(location)
            let range = ns.range(of: "\n\n", options: [], range: NSRange(location: location, length: length - location))
            if range.location == NSNotFound { break }
            location = range.location + range.length
        }
        return starts
    }
}

struct ScriptRoute: Hashable {
    let id: UUID
    let present: Bool
}

@main
struct TeleprompterApp: App {
    @StateObject private var pro = ProStore(productID: "com.twotouch.teleprompter.pro")
    @StateObject private var store = ScriptStore()

    var body: some Scene {
        WindowGroup {
            ScriptListView()
                .environmentObject(pro)
                .environmentObject(store)
        }
    }
}

struct ScriptListView: View {
    @EnvironmentObject private var pro: ProStore
    @EnvironmentObject private var store: ScriptStore

    @State private var path: [ScriptRoute] = []
    @State private var showPaywall = false
    @State private var showImporter = false
    @State private var showNewAlert = false
    @State private var newTitle = ""
    @State private var errorMessage: String?
    @State private var selectionMode = false
    @State private var selection = Set<UUID>()
    @State private var confirmBulkDelete = false

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if store.scripts.isEmpty {
                    emptyState
                } else {
                    scriptList
                }
            }
            .navigationTitle("テレプロンプター 原稿")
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
                    if !store.scripts.isEmpty {
                        Button(selectionMode ? "完了" : "選択") {
                            selectionMode.toggle()
                            selection.removeAll()
                        }
                    }
                    Button {
                        showImporter = true
                    } label: {
                        Image(systemName: "square.and.arrow.down")
                    }
                    .accessibilityLabel("ファイルを取り込む")
                    Button {
                        addNew()
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("新しい原稿")
                }
            }
            .navigationDestination(for: ScriptRoute.self) { route in
                if let item = store.scripts.first(where: { $0.id == route.id }) {
                    if route.present {
                        PrompterView(script: item)
                    } else {
                        ScriptEditorView(item: item, focusBody: item.body.isEmpty)
                    }
                } else {
                    Text("この原稿は削除されました。")
                        .foregroundStyle(.secondary)
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView(
                    title: "テレプロンプター 原稿 Pro",
                    features: [
                        "音声追従（声に合わせて自動スクロール）",
                        "セルフィー録画・原稿の数制限なし",
                        "広告なし・端末内だけで処理",
                    ]
                )
                .environmentObject(pro)
            }
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.plainText, .rtf, .pdf],
                allowsMultipleSelection: false
            ) { result in
                handleImport(result)
            }
            .alert("新しい原稿", isPresented: $showNewAlert) {
                TextField("タイトル", text: $newTitle)
                Button("作成") { createNew() }
                Button("キャンセル", role: .cancel) {}
            }
            .confirmationDialog(
                "選択した\(selection.count)件を削除しますか？",
                isPresented: $confirmBulkDelete,
                titleVisibility: .visible
            ) {
                Button("削除", role: .destructive) {
                    store.delete(ids: selection)
                    selection.removeAll()
                    selectionMode = false
                }
                Button("キャンセル", role: .cancel) {}
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "text.alignleft")
                .font(.system(size: 46))
                .foregroundStyle(Color.accentColor)
            Text("テレプロンプター 原稿")
                .font(.title.bold())
            Text("原稿を書いて、大きな文字で読み上げ表示。声に合わせて自動でスクロールします。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button {
                addNew()
            } label: {
                Label("原稿を作成", systemImage: "square.and.pencil")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.horizontal, 40)
            Button {
                showImporter = true
            } label: {
                Label("TXT / RTF / PDF を取り込む", systemImage: "square.and.arrow.down")
                    .font(.subheadline)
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

    private var scriptList: some View {
        List {
            ForEach(store.scripts) { item in
                if selectionMode {
                    Button {
                        if selection.contains(item.id) {
                            selection.remove(item.id)
                        } else {
                            selection.insert(item.id)
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: selection.contains(item.id) ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(selection.contains(item.id) ? Color.accentColor : Color.secondary)
                            rowContent(item)
                        }
                    }
                    .foregroundStyle(.primary)
                } else {
                    NavigationLink(value: ScriptRoute(id: item.id, present: true)) {
                        rowContent(item)
                    }
                    .contextMenu {
                        Button {
                            path.append(ScriptRoute(id: item.id, present: false))
                        } label: {
                            Label("編集", systemImage: "pencil")
                        }
                        Button(role: .destructive) {
                            store.delete(ids: [item.id])
                        } label: {
                            Label("削除", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            if selectionMode {
                HStack {
                    Text("\(selection.count)件を選択中")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button(role: .destructive) {
                        confirmBulkDelete = true
                    } label: {
                        Label("削除", systemImage: "trash")
                    }
                    .disabled(selection.isEmpty)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.bar)
            }
        }
    }

    private func rowContent(_ item: ScriptItem) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.title.isEmpty ? "無題の原稿" : item.title)
                .font(.headline)
                .lineLimit(1)
            Text("\(item.body.count)文字 ・ \(item.updatedAt.formatted(date: .abbreviated, time: .shortened))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func addNew() {
        if !pro.isPro && store.scripts.count >= 1 {
            showPaywall = true
            return
        }
        newTitle = ""
        showNewAlert = true
    }

    private func createNew() {
        let title = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let item = store.add(title: title.isEmpty ? "無題の原稿" : title, body: "")
        path.append(ScriptRoute(id: item.id, present: false))
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .failure(let error):
            errorMessage = error.localizedDescription
        case .success(let urls):
            guard let url = urls.first else { return }
            if !pro.isPro && store.scripts.count >= 1 {
                showPaywall = true
                return
            }
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            guard let text = Self.readText(from: url), !text.isEmpty else {
                errorMessage = "このファイルからテキストを読み取れませんでした。"
                return
            }
            let title = url.deletingPathExtension().lastPathComponent
            let item = store.add(title: title, body: text)
            errorMessage = nil
            path.append(ScriptRoute(id: item.id, present: true))
        }
    }

    static func readText(from url: URL) -> String? {
        let ext = url.pathExtension.lowercased()
        if ext == "pdf" {
            if let doc = PDFDocument(url: url) {
                return doc.string ?? ""
            }
            return nil
        }
        if ext == "rtf" {
            if let attributed = try? NSAttributedString(url: url, options: [:], documentAttributes: nil) {
                return attributed.string
            }
            return nil
        }
        if let data = try? Data(contentsOf: url) {
            if let s = String(data: data, encoding: .utf8) { return s }
            if let s = String(data: data, encoding: .utf16) { return s }
            if let s = String(data: data, encoding: .shiftJIS) { return s }
        }
        return nil
    }
}

struct ScriptEditorView: View {
    @EnvironmentObject private var store: ScriptStore
    @Environment(\.dismiss) private var dismiss

    @State var item: ScriptItem
    var focusBody: Bool = false

    var body: some View {
        Form {
            Section("タイトル") {
                TextField("原稿のタイトル", text: $item.title)
            }
            Section("原稿本文") {
                TextEditor(text: $item.body)
                    .font(.body)
                    .frame(minHeight: 320)
            }
            Section {
                Text("\(item.body.count)文字 ・ 空行で区切るとセクションとして使えます")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("原稿を編集")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("保存") {
                    store.update(item)
                    dismiss()
                }
                .bold()
            }
        }
    }
}
