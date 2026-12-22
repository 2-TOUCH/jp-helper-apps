import SwiftUI
import Combine
import AVFoundation
import Photos
import UIKit

private struct TextHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 1
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

struct PrompterView: View {
    @EnvironmentObject private var pro: ProStore
    @Environment(\.dismiss) private var dismiss

    let script: ScriptItem

    @AppStorage("prompterFontSize") private var fontSize: Double = 44
    @AppStorage("prompterMargin") private var margin: Double = 24
    @AppStorage("prompterSpeed") private var speed: Double = 80
    @AppStorage("prompterMirrorH") private var mirrorH = false
    @AppStorage("prompterMirrorV") private var mirrorV = false
    @AppStorage("prompterCenter") private var center = false

    @StateObject private var voice = VoiceTracker()
    @StateObject private var camera = CameraController()

    @State private var offset: CGFloat = 0
    @State private var textHeight: CGFloat = 1
    @State private var viewportHeight: CGFloat = 1
    @State private var playing = false
    @State private var voiceMode = false
    @State private var selfie = false
    @State private var focusLocked = false
    @State private var showSettings = false
    @State private var showPaywall = false
    @State private var toastText = ""
    @State private var normScript = ""
    @State private var normPos = 0
    @State private var segmentIndex = 0

    private let timer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()
    private let topFraction: CGFloat = 0.20
    private let anchorFraction: CGFloat = 0.35

    private var topInset: CGFloat { viewportHeight * topFraction }
    private var anchorShift: CGFloat { (anchorFraction - topFraction) * viewportHeight }
    private var maxOffset: CGFloat {
        max(0, textHeight - anchorShift)
    }
    private var bodyText: String {
        script.body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "（原稿が空です。一覧に戻って編集してください）" : script.body
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if selfie {
                CameraPreviewView(session: camera.session) { point in
                    camera.focus(at: point)
                }
                .ignoresSafeArea()
                Color.black.opacity(0.30).ignoresSafeArea()
            }

            GeometryReader { geo in
                textArea(size: geo.size)
            }
            .ignoresSafeArea()

            controls
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .persistentSystemOverlays(.hidden)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            normScript = Self.normalized(script.body)
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            voice.stop()
            camera.stop()
        }
        .onReceive(timer) { _ in
            guard playing, !voiceMode else { return }
            offset = min(maxOffset, offset + CGFloat(speed) / 60.0)
            if offset >= maxOffset {
                playing = false
            }
        }
        .onReceive(voice.$transcript.removeDuplicates()) { transcript in
            follow(transcript)
        }
        .onChange(of: camera.recordingURL) { _, url in
            if let url {
                saveRecordedVideo(url)
            }
        }
        .onChange(of: fontSize) { _, _ in
            // text height will be re-measured via preference
        }
        .sheet(isPresented: $showSettings) {
            PrompterSettingsSheet()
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
    }

    private func textArea(size: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            Text(bodyText)
                .font(.system(size: CGFloat(fontSize), weight: .semibold))
                .foregroundColor(.white)
                .multilineTextAlignment(center ? .center : .leading)
                .lineSpacing(10)
                .frame(width: max(120, size.width - CGFloat(margin) * 2), alignment: center ? .center : .leading)
                .fixedSize(horizontal: false, vertical: true)
                .background(
                    GeometryReader { g in
                        Color.clear.preference(key: TextHeightKey.self, value: g.size.height)
                    }
                )
                .offset(x: CGFloat(margin), y: topInset - offset)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .scaleEffect(x: mirrorH ? -1 : 1, y: mirrorV ? -1 : 1)
        .clipped()
        .onAppear {
            viewportHeight = max(size.height, 1)
        }
        .onChange(of: size.height) { _, h in
            viewportHeight = max(h, 1)
            offset = min(max(0, offset), maxOffset)
        }
        .onPreferenceChange(TextHeightKey.self) { value in
            textHeight = max(value, 1)
            offset = min(max(0, offset), maxOffset)
        }
    }

    private var controls: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                Button {
                    voice.stop()
                    camera.stop()
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.title3.weight(.bold))
                        .frame(width: 40, height: 40)
                }
                .accessibilityLabel("終了")
                Text(script.title.isEmpty ? "無題の原稿" : script.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Spacer()
                if voiceMode {
                    micMeter
                }
                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.title3)
                        .frame(width: 40, height: 40)
                }
                .accessibilityLabel("表示設定")
            }
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.black.opacity(0.55))
            .padding(.top, 8)

            if !toastText.isEmpty {
                Text(toastText)
                    .font(.footnote)
                    .foregroundColor(.yellow)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.6), in: Capsule())
                    .padding(.top, 6)
            } else if !voice.statusText.isEmpty {
                Text(voice.statusText)
                    .font(.footnote)
                    .foregroundColor(.yellow)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.6), in: Capsule())
                    .padding(.top, 6)
            }

            Spacer()

            VStack(spacing: 10) {
                if !script.body.isEmpty && script.segmentStarts.count > 1 {
                    HStack(spacing: 12) {
                        Button {
                            jumpToSegment(segmentIndex - 1)
                        } label: {
                            Label("前のカード", systemImage: "chevron.left")
                                .font(.caption)
                        }
                        .disabled(segmentIndex <= 0)
                        Text("カード \(min(segmentIndex + 1, script.segmentStarts.count)) / \(script.segmentStarts.count)")
                            .font(.caption)
                            .foregroundColor(.white)
                        Button {
                            jumpToSegment(segmentIndex + 1)
                        } label: {
                            Label("次のカード", systemImage: "chevron.right")
                                .font(.caption)
                        }
                        .disabled(segmentIndex >= script.segmentStarts.count - 1)
                    }
                    .foregroundColor(.white)
                }

                HStack(spacing: 16) {
                    Button {
                        restart()
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.title3)
                            .frame(width: 42, height: 42)
                    }
                    .accessibilityLabel("最初に戻る")

                    Button {
                        toggleMode()
                    } label: {
                        Image(systemName: voiceMode ? "waveform" : "speedometer")
                            .font(.title3)
                            .frame(width: 42, height: 42)
                    }
                    .accessibilityLabel(voiceMode ? "音声追従モード" : "速度モード")

                    Button {
                        togglePlay()
                    } label: {
                        Image(systemName: playing ? "pause.fill" : "play.fill")
                            .font(.title.weight(.bold))
                            .frame(width: 64, height: 64)
                            .background(Color.accentColor, in: Circle())
                    }
                    .accessibilityLabel(playing ? "一時停止" : "再生")

                    Button {
                        toggleSelfie()
                    } label: {
                        Image(systemName: selfie ? "person.fill.viewfinder" : "camera")
                            .font(.title3)
                            .frame(width: 42, height: 42)
                    }
                    .accessibilityLabel("セルフィー録画")

                    if selfie {
                        Button {
                            toggleRecording()
                        } label: {
                            Image(systemName: camera.isRecording ? "stop.circle.fill" : "record.circle")
                                .font(.title2)
                                .foregroundColor(camera.isRecording ? .red : .white)
                                .frame(width: 42, height: 42)
                        }
                        .accessibilityLabel(camera.isRecording ? "録画を停止" : "録画を開始")
                    }
                    Button {
                        camera.toggleFocusLock()
                        focusLocked.toggle()
                        showToast(focusLocked ? "フォーカス・露出を固定しました" : "フォーカス・露出を自動に戻しました")
                    } label: {
                        Image(systemName: focusLocked ? "lock.fill" : "lock.open")
                            .font(.title3)
                            .frame(width: 42, height: 42)
                    }
                    .accessibilityLabel("フォーカス固定")
                    .opacity(selfie ? 1 : 0.4)
                    .disabled(!selfie)

                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "textformat.size")
                            .font(.title3)
                            .frame(width: 42, height: 42)
                    }
                    .accessibilityLabel("表示設定")
                }
                .foregroundColor(.white)

                Text(voiceMode ? "声に合わせて自動スクロール（オフスクリプト時は停止）" : "速度モード ・ \(Int(speed)) pt/秒")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.7))
            }
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(Color.black.opacity(0.55))
        }
    }

    private var micMeter: some View {
        GeometryReader { g in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.2))
                Capsule().fill(Color.green)
                    .frame(width: max(2, g.size.width * CGFloat(voice.level)))
            }
        }
        .frame(width: 70, height: 8)
    }

    private func togglePlay() {
        if playing {
            playing = false
            if voiceMode {
                voice.stop()
            }
        } else {
            if offset >= maxOffset - 1 && !voiceMode {
                offset = 0
                normPos = 0
            }
            playing = true
            if voiceMode {
                voice.requestAuthorization { ok in
                    if ok {
                        voice.start()
                    } else {
                        playing = false
                    }
                }
            }
        }
    }

    private func toggleMode() {
        if voiceMode {
            voiceMode = false
            voice.stop()
            playing = false
            return
        }
        if !pro.isPro {
            showPaywall = true
            return
        }
        voiceMode = true
        playing = false
        normPos = 0
        offset = 0
        showToast("再生を押すと音声追従を開始します")
    }

    private func toggleSelfie() {
        if selfie {
            if camera.isRecording {
                camera.stopRecording()
            }
            camera.stop()
            selfie = false
            return
        }
        if !pro.isPro {
            showPaywall = true
            return
        }
        selfie = true
        camera.start()
    }

    private func toggleRecording() {
        if !selfie { return }
        if camera.isRecording {
            camera.stopRecording()
        } else {
            camera.startRecording()
            showToast("録画中… 停止ボタンでもう一度")
        }
    }

    private func restart() {
        offset = 0
        normPos = 0
        segmentIndex = 0
        playing = false
        if voiceMode {
            voice.stop()
        }
    }

    private func jumpToSegment(_ index: Int) {
        let starts = script.segmentStarts
        guard !starts.isEmpty else { return }
        let clamped = max(0, min(index, starts.count - 1))
        segmentIndex = clamped
        let charIndex = starts[clamped]
        let total = max(script.body.count, 1)
        let fraction = CGFloat(charIndex) / CGFloat(total)
        offset = min(max(0, textHeight * fraction - anchorShift), maxOffset)
        normPos = Int(CGFloat(max(normScript.count, 1)) * fraction)
    }

    private func showToast(_ text: String) {
        toastText = text
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
            if toastText == text {
                toastText = ""
            }
        }
    }

    private func follow(_ transcript: String) {
        guard voiceMode, playing else { return }
        let norm = Self.normalized(transcript)
        guard norm.count >= 4, !normScript.isEmpty else { return }
        let ns = normScript as NSString
        let len = ns.length
        guard len > 0 else { return }
        for k in [18, 12, 8, 5, 4] {
            guard norm.count >= k else { continue }
            let chunk = String(norm.suffix(k))
            let start = max(0, min(normPos - 40, len - 1))
            if start >= len { continue }
            let range = ns.range(of: chunk, options: [], range: NSRange(location: start, length: len - start))
            if range.location != NSNotFound {
                let newPos = min(range.location + range.length, len)
                if newPos >= normPos {
                    normPos = newPos
                    let fraction = CGFloat(normPos) / CGFloat(len)
                    let target = textHeight * fraction - anchorShift
                    offset = min(max(0, target), maxOffset)
                    updateSegmentIndex()
                }
                break
            }
        }
    }

    private func updateSegmentIndex() {
        let starts = script.segmentStarts
        guard !starts.isEmpty, !normScript.isEmpty else { return }
        let total = max(script.body.count, 1)
        let approxChar = Int(CGFloat(total) * CGFloat(normPos) / CGFloat(max(normScript.count, 1)))
        var idx = 0
        for (i, s) in starts.enumerated() where s <= approxChar {
            idx = i
        }
        segmentIndex = idx
    }

    private func saveRecordedVideo(_ url: URL) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            DispatchQueue.main.async {
                guard status == .authorized || status == .limited else {
                    showToast("写真への追加が許可されていません")
                    try? FileManager.default.removeItem(at: url)
                    camera.recordingURL = nil
                    return
                }
                PHPhotoLibrary.shared().performChanges({
                    PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: url)
                }) { success, _ in
                    DispatchQueue.main.async {
                        showToast(success ? "動画を写真に保存しました" : "動画の保存に失敗しました")
                        try? FileManager.default.removeItem(at: url)
                        camera.recordingURL = nil
                    }
                }
            }
        }
    }

    static func normalized(_ s: String) -> String {
        String(s.lowercased().filter { !$0.isWhitespace && !$0.isPunctuation && !$0.isSymbol && !$0.isNewline })
    }
}

struct PrompterSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("prompterFontSize") private var fontSize: Double = 44
    @AppStorage("prompterMargin") private var margin: Double = 24
    @AppStorage("prompterSpeed") private var speed: Double = 80
    @AppStorage("prompterMirrorH") private var mirrorH = false
    @AppStorage("prompterMirrorV") private var mirrorV = false
    @AppStorage("prompterCenter") private var center = false

    var body: some View {
        NavigationStack {
            Form {
                Section("文字サイズ") {
                    Slider(value: $fontSize, in: 24...110, step: 2)
                    Text("\(Int(fontSize)) pt ・ 小さい文字から特大まで").font(.caption).foregroundStyle(.secondary)
                }
                Section("左右の余白（狭くすると視線移動が減ります）") {
                    Slider(value: $margin, in: 8...140, step: 4)
                    Text("\(Int(margin)) pt").font(.caption).foregroundStyle(.secondary)
                }
                Section("スクロール速度（速度モード）") {
                    Slider(value: $speed, in: 20...260, step: 5)
                    Text("\(Int(speed)) pt/秒").font(.caption).foregroundStyle(.secondary)
                }
                Section("表示") {
                    Toggle("左右反転（ミラーガラス用）", isOn: $mirrorH)
                    Toggle("上下反転", isOn: $mirrorV)
                    Toggle("中央揃え", isOn: $center)
                }
                Section {
                    Text("反転は、テレプロンプターのガラス越しに原稿を読ませるときに使います。設定は自動で保存されます。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("表示設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完了") { dismiss() }.bold()
                }
            }
        }
    }
}
