import SwiftUI
import PDFKit
import UniformTypeIdentifiers

@main
struct PDFPassUnlockApp: App {
    @StateObject private var pro = ProStore(productID: "com.twotouch.pdfpassunlock.pro")

    var body: some Scene {
        WindowGroup {
            UnlockView().environmentObject(pro)
        }
    }
}

struct UnlockView: View {
    @EnvironmentObject private var pro: ProStore
    @AppStorage("freeExportsUsed") private var freeExportsUsed = 0

    @State private var pdf: PDFDocument?
    @State private var fileName = "document"
    @State private var password = ""
    @State private var isUnlocked = false
    @State private var statusMessage: String?
    @State private var errorMessage: String?
    @State private var showPicker = false
    @State private var showPaywall = false
    @State private var showExporter = false
    @State private var exportData: Data?
    @State private var exportName = "unlocked.pdf"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    VStack(spacing: 8) {
                        Image(systemName: "lock.open.doc.fill")
                            .font(.system(size: 46))
                            .foregroundStyle(Color.accentColor)
                        Text("PDF パスワード 解除")
                            .font(.largeTitle.bold())
                            .multilineTextAlignment(.center)
                        Text("パスワード付きPDFを端末内で解除して保存")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 8)

                    if pdf == nil {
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
                    } else {
                        fileCard
                        if isUnlocked {
                            successCard
                        } else {
                            passwordCard
                        }
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                    }
                    if let statusMessage, isUnlocked {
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
                    title: "PDF パスワード 解除 Pro",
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

    private var fileCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "doc.fill").foregroundStyle(Color.accentColor)
                Text(fileName + ".pdf")
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                if let pdf {
                    Text("\(pdf.pageCount)ページ")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            Button("別のPDFを選ぶ") {
                showPicker = true
            }
            .font(.footnote)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.secondary.opacity(0.12)))
    }

    private var passwordCard: some View {
        VStack(spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "lock.fill").foregroundStyle(.orange)
                Text("このPDFはパスワードで保護されています")
                    .font(.subheadline.bold())
                Spacer()
            }
            SecureField("パスワードを入力", text: $password)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            Button {
                tryUnlock()
            } label: {
                Text("ロックを解除")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .disabled(password.isEmpty)
            Text("自分が設定したパスワードを入力してください。")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.orange.opacity(0.10)))
    }

    private var successCard: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                Text("解除できました")
                    .font(.subheadline.bold())
                Spacer()
            }
            Button {
                save()
            } label: {
                Label("パスワードなしで保存", systemImage: "square.and.arrow.down")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.green.opacity(0.10)))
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
                guard let doc = PDFDocument(data: data) else {
                    errorMessage = "PDFを読み込めませんでした。"
                    return
                }
                pdf = doc
                fileName = url.deletingPathExtension().lastPathComponent
                password = ""
                errorMessage = nil
                statusMessage = nil
                if doc.isLocked {
                    isUnlocked = false
                } else {
                    isUnlocked = true
                    statusMessage = "このPDFはパスワードで保護されていません。そのまま保存できます。"
                }
            } catch {
                errorMessage = "ファイルを読み込めませんでした: \(error.localizedDescription)"
            }
        }
    }

    private func tryUnlock() {
        guard let doc = pdf else { return }
        if doc.unlock(withPassword: password) {
            isUnlocked = true
            errorMessage = nil
            statusMessage = "パスワードを解除しました。"
        } else {
            errorMessage = "パスワードが正しくありません。"
        }
    }

    private func save() {
        guard let doc = pdf, isUnlocked else { return }
        if !pro.isPro && freeExportsUsed >= 1 {
            showPaywall = true
            return
        }
        guard let data = doc.dataRepresentation() else {
            errorMessage = "保存データを作成できませんでした。"
            return
        }
        exportData = data
        exportName = fileName + "-unlocked.pdf"
        showExporter = true
    }
}
