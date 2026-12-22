import SwiftUI
import PhotosUI
import Photos
import ImageIO
import UniformTypeIdentifiers

@main
struct PhotoDateFixApp: App {
    @StateObject private var pro = ProStore(productID: "com.twotouch.photodatefix.pro")

    var body: some Scene {
        WindowGroup {
            PhotoDateFixView().environmentObject(pro)
        }
    }
}

struct PhotoPicker: UIViewControllerRepresentable {
    var onPicked: ([UIImage]) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .images
        config.selectionLimit = 0
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    final class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: PhotoPicker

        init(_ parent: PhotoPicker) { self.parent = parent }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            var images: [UIImage] = []
            var remaining = 0
            for result in results where result.itemProvider.canLoadObject(ofClass: UIImage.self) {
                remaining += 1
                result.itemProvider.loadObject(ofClass: UIImage.self) { object, _ in
                    if let image = object as? UIImage {
                        DispatchQueue.main.async { images.append(image) }
                    }
                    DispatchQueue.main.async {
                        remaining -= 1
                        if remaining == 0 {
                            self.parent.onPicked(images)
                        }
                    }
                }
            }
            if remaining == 0 {
                DispatchQueue.main.async { self.parent.onPicked(images) }
            }
        }
    }
}

struct PhotoDateFixView: View {
    @EnvironmentObject private var pro: ProStore
    @AppStorage("freeExportsUsed") private var freeExportsUsed = 0

    @State private var images: [UIImage] = []
    @State private var newDate = Date()
    @State private var showPicker = false
    @State private var showPaywall = false
    @State private var errorMessage: String?
    @State private var statusMessage: String?
    @State private var working = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    VStack(spacing: 8) {
                        Image(systemName: "calendar.badge.clock")
                            .font(.system(size: 44))
                            .foregroundStyle(Color.accentColor)
                        Text("写真 日付 修正")
                            .font(.largeTitle.bold())
                            .multilineTextAlignment(.center)
                        Text("写真の撮影日（EXIF）をまとめて変更して、写真ライブラリに保存します。")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 8)

                    Button {
                        showPicker = true
                    } label: {
                        Label(images.isEmpty ? "写真を選ぶ" : "写真を追加", systemImage: "photo.on.rectangle.angled")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)

                    if !images.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(images.indices, id: \.self) { i in
                                    ZStack(alignment: .topTrailing) {
                                        Image(uiImage: images[i])
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 84, height: 84)
                                            .clipShape(RoundedRectangle(cornerRadius: 10))
                                        Button {
                                            images.remove(at: i)
                                        } label: {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundStyle(.white, .black.opacity(0.6))
                                        }
                                        .padding(4)
                                        .accessibilityLabel("削除")
                                    }
                                }
                            }
                            .padding(.horizontal, 2)
                        }
                        HStack {
                            Text("\(images.count)枚を選択中")
                                .font(.subheadline)
                            Spacer()
                            Button("全部外す") { images.removeAll() }
                                .font(.footnote)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("新しい日付と時刻")
                                .font(.headline)
                            DatePicker("", selection: $newDate, displayedComponents: [.date, .hourAndMinute])
                                .datePickerStyle(.compact)
                                .labelsHidden()
                                .environment(\.locale, Locale(identifier: "ja_JP"))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Button {
                            save()
                        } label: {
                            Label(working ? "保存中…" : "日付を変更して保存", systemImage: "square.and.arrow.down")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(working)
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
                    Text("変更後の写真は新しい写真としてライブラリに追加されます。元の写真はそのまま残ります。")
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
                    title: "写真 日付 修正 Pro",
                    features: [
                        "保存回数の制限なし",
                        "広告なし・端末内だけで処理",
                        "今後の機能も追加費用なし",
                    ]
                )
                .environmentObject(pro)
            }
            .sheet(isPresented: $showPicker) {
                PhotoPicker { picked in
                    if !picked.isEmpty {
                        images.append(contentsOf: picked)
                        errorMessage = nil
                        statusMessage = nil
                    }
                }
            }
        }
    }

    private func stampString(_ date: Date) -> String {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.timeZone = .current
        df.dateFormat = "yyyy:MM:dd HH:mm:ss"
        return df.string(from: date)
    }

    private func datedJPEG(from image: UIImage, stamp: String) -> Data? {
        guard let cg = image.cgImage else { return nil }
        let data = NSMutableData()
        guard let dest = CGImageDestinationCreateWithData(data as CFMutableData, UTType.jpeg.identifier as CFString, 1, nil) else {
            return nil
        }
        let props: [CFString: Any] = [
            kCGImageDestinationLossyCompressionQuality: 0.9,
            kCGImagePropertyExifDictionary: [
                kCGImagePropertyExifDateTimeOriginal: stamp,
                kCGImagePropertyExifDateTimeDigitized: stamp,
            ],
            kCGImagePropertyTIFFDictionary: [
                kCGImagePropertyTIFFDateTime: stamp,
            ],
        ]
        CGImageDestinationAddImage(dest, cg, props as CFDictionary)
        guard CGImageDestinationFinalize(dest) else { return nil }
        return data as Data
    }

    private func save() {
        guard !images.isEmpty else { return }
        if !pro.isPro && freeExportsUsed >= 1 {
            showPaywall = true
            return
        }
        errorMessage = nil
        statusMessage = nil
        working = true
        let stamp = stampString(newDate)
        let count = images.count
        var files: [URL] = []
        let tmp = FileManager.default.temporaryDirectory
        for (i, image) in images.enumerated() {
            guard let data = datedJPEG(from: image, stamp: stamp) else { continue }
            let url = tmp.appendingPathComponent("dated-\(UUID().uuidString)-\(i).jpg")
            if (try? data.write(to: url)) != nil {
                files.append(url)
            }
        }
        guard !files.isEmpty else {
            working = false
            errorMessage = "写真を書き出せませんでした。"
            return
        }
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            DispatchQueue.main.async {
                guard status == .authorized || status == .limited else {
                    working = false
                    errorMessage = "写真への追加が許可されていません。設定アプリで許可してください。"
                    return
                }
                PHPhotoLibrary.shared().performChanges({
                    for url in files {
                        PHAssetChangeRequest.creationRequestForAssetFromImage(atFileURL: url)
                    }
                }) { success, error in
                    DispatchQueue.main.async {
                        working = false
                        for url in files { try? FileManager.default.removeItem(at: url) }
                        if success {
                            freeExportsUsed += 1
                            images.removeAll()
                            statusMessage = "\(count)枚の写真を新しい日付で保存しました。"
                        } else {
                            errorMessage = "保存に失敗しました: \(error?.localizedDescription ?? "不明なエラー")"
                        }
                    }
                }
            }
        }
    }
}
