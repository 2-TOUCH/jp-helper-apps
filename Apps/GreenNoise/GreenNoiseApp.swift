import SwiftUI
import AVFoundation

@main
struct GreenNoiseApp: App {
    @StateObject private var pro = ProStore(productID: "com.twotouch.greennoise.pro")

    var body: some Scene {
        WindowGroup {
            GreenNoiseView().environmentObject(pro)
        }
    }
}

@MainActor
final class GreenNoiseController: ObservableObject {
    @Published var isPlaying = false
    @Published var volume: Double = 0.6 {
        didSet {
            if isPlaying { engine.mainMixerNode.outputVolume = Float(volume) }
        }
    }
    @Published var timerMinutes = 0

    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?
    private var sleepTask: Task<Void, Never>?

    func toggle() {
        if isPlaying { stop() } else { start() }
    }

    func start() {
        guard !isPlaying else { return }
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default, options: [])
            try session.setActive(true)
        } catch {
            return
        }

        let hwFormat = engine.outputNode.inputFormat(forBus: 0)
        let sampleRate = hwFormat.sampleRate > 0 ? hwFormat.sampleRate : 48000
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2) else {
            return
        }

        // Green noise: white noise through a broad band-pass centred around 500 Hz.
        let fc = 520.0
        let q = 0.55
        let w0 = 2.0 * Double.pi * fc / sampleRate
        let alpha = sin(w0) / (2.0 * q)
        let a0 = 1.0 + alpha
        let b0 = alpha / a0
        let b1 = 0.0
        let b2 = -alpha / a0
        let a1 = (-2.0 * cos(w0)) / a0
        let a2 = (1.0 - alpha) / a0

        var x1 = 0.0
        var x2 = 0.0
        var y1 = 0.0
        var y2 = 0.0
        var rng: UInt32 = 0x9E3779B9

        let node = AVAudioSourceNode(format: format) { _, _, frameCount, audioBufferList -> OSStatus in
            let abl = UnsafeMutableAudioBufferListPointer(audioBufferList)
            for frame in 0..<Int(frameCount) {
                rng ^= rng << 13
                rng ^= rng >> 17
                rng ^= rng << 5
                let white = (Double(rng) / Double(UInt32.max)) * 2.0 - 1.0
                let y = b0 * white + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
                x2 = x1
                x1 = white
                y2 = y1
                y1 = y
                let sample = Float(max(-1.0, min(1.0, y * 2.6)))
                for buffer in abl {
                    if let mData = buffer.mData {
                        let buf = mData.assumingMemoryBound(to: Float.self)
                        buf[frame] = sample
                    }
                }
            }
            return noErr
        }

        sourceNode = node
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = Float(volume)
        engine.prepare()
        do {
            try engine.start()
            isPlaying = true
        } catch {
            engine.detach(node)
            sourceNode = nil
            isPlaying = false
        }
    }

    func stop() {
        engine.stop()
        if let node = sourceNode {
            engine.detach(node)
            sourceNode = nil
        }
        isPlaying = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        sleepTask?.cancel()
        sleepTask = nil
        timerMinutes = 0
    }

    func setTimer(minutes: Int) {
        sleepTask?.cancel()
        sleepTask = nil
        timerMinutes = minutes
        guard minutes > 0 else { return }
        sleepTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(Double(minutes) * 60))
            guard !Task.isCancelled else { return }
            self?.stop()
        }
    }
}

struct GreenNoiseView: View {
    @EnvironmentObject private var pro: ProStore
    @StateObject private var audio = GreenNoiseController()
    @State private var showPaywall = false

    private let timerOptions: [(label: String, minutes: Int)] = [
        ("オフ", 0),
        ("15分", 15),
        ("30分", 30),
        ("1時間", 60),
        ("2時間", 120),
        ("4時間", 240),
        ("8時間", 480),
    ]

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Spacer()
                Button {
                    showPaywall = true
                } label: {
                    Image(systemName: "crown")
                }
                .accessibilityLabel("Pro")
            }

            VStack(spacing: 6) {
                Text("グリーンノイズ")
                    .font(.largeTitle.bold())
                Text("やわらかい中間帯のノイズで、眠りと集中をサポート")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            Button {
                audio.toggle()
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.accentColor.opacity(0.15))
                        .frame(width: 190, height: 190)
                    Circle()
                        .fill(Color.accentColor)
                        .frame(width: 130, height: 130)
                    Image(systemName: audio.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(audio.isPlaying ? "一時停止" : "再生")

            Text(audio.isPlaying ? "再生中" : "タップして再生")
                .font(.headline)
                .foregroundStyle(.secondary)

            VStack(spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: "speaker.fill")
                    Slider(value: $audio.volume, in: 0...1)
                    Image(systemName: "speaker.wave.3.fill")
                }
                HStack {
                    Text("スリープタイマー")
                        .font(.subheadline)
                    Spacer()
                    Menu {
                        ForEach(timerOptions.indices, id: \.self) { i in
                            Button(timerOptions[i].label) {
                                chooseTimer(timerOptions[i].minutes)
                            }
                        }
                    } label: {
                        Text(timerLabel)
                            .font(.subheadline.bold())
                    }
                }
            }
            .padding(18)
            .background(RoundedRectangle(cornerRadius: 18).fill(Color.secondary.opacity(0.12)))

            Spacer()

            Text("音量は小さめから。運転中・入眠時は安全に配慮してください。")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(22)
        .sheet(isPresented: $showPaywall) {
            PaywallView(
                title: "グリーンノイズ Pro",
                features: [
                    "15分より長いスリープタイマー",
                    "広告なし・オフラインで動作",
                    "今後の機能も追加費用なし",
                ]
            )
            .environmentObject(pro)
        }
    }

    private var timerLabel: String {
        guard audio.timerMinutes > 0 else { return "オフ" }
        return timerOptions.first(where: { $0.minutes == audio.timerMinutes })?.label ?? "\(audio.timerMinutes)分"
    }

    private func chooseTimer(_ minutes: Int) {
        if minutes > 15 && !pro.isPro {
            showPaywall = true
            return
        }
        audio.setTimer(minutes: minutes)
    }
}
