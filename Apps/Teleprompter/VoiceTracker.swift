import Foundation
import Speech
import AVFoundation

/// On-device speech recognition used for voice-follow teleprompting.
/// Keeps a rolling transcript and a mic level; no network is required when
/// on-device recognition is available.
final class VoiceTracker: NSObject, ObservableObject {
    @Published var listening = false
    @Published var transcript = ""
    @Published var level: Float = 0
    @Published var statusText = ""

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "ja-JP"))
    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var restarting = false

    func requestAuthorization(_ completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { status in
            DispatchQueue.main.async {
                guard status == .authorized else {
                    self.statusText = "音声認識の許可がありません。設定アプリで許可してください。"
                    completion(false)
                    return
                }
                AVAudioApplication.requestRecordPermission { granted in
                    DispatchQueue.main.async {
                        if !granted {
                            self.statusText = "マイクの許可がありません。設定アプリで許可してください。"
                        }
                        completion(granted)
                    }
                }
            }
        }
    }

    func start() {
        stop()
        transcript = ""
        level = 0
        statusText = ""
        guard recognizer != nil else {
            statusText = "日本語の音声認識を利用できません。"
            return
        }
        listening = true
        restarting = false
        beginRecognition()
    }

    func stop() {
        listening = false
        restarting = false
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)
        task?.cancel()
        task = nil
        request?.endAudio()
        request = nil
        level = 0
    }

    private func beginRecognition() {
        guard listening, let recognizer else { return }
        task?.cancel()
        task = nil

        let req = SFSpeechAudioBufferRecognitionRequest()
        req.shouldReportPartialResults = true
        if recognizer.supportsOnDeviceRecognition {
            req.requiresOnDeviceRecognition = true
        }
        request = req

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetoothHFP])
            try session.setActive(true)

            let input = audioEngine.inputNode
            let format = input.outputFormat(forBus: 0)
            input.removeTap(onBus: 0)
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
                self?.request?.append(buffer)
                if let level = self?.rms(buffer) {
                    DispatchQueue.main.async {
                        self?.level = level
                    }
                }
            }
            audioEngine.prepare()
            if !audioEngine.isRunning {
                try audioEngine.start()
            }
        } catch {
            statusText = "音声認識を開始できませんでした。"
            listening = false
            return
        }

        task = recognizer.recognitionTask(with: req) { [weak self] result, error in
            DispatchQueue.main.async {
                guard let self, self.listening else { return }
                if let result {
                    self.transcript = result.bestTranscription.formattedString
                }
                if error != nil || (result?.isFinal ?? false) {
                    self.scheduleRestart()
                }
            }
        }
    }

    private func scheduleRestart() {
        guard listening, !restarting else { return }
        restarting = true
        task?.cancel()
        task = nil
        request?.endAudio()
        request = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self else { return }
            self.restarting = false
            if self.listening {
                self.beginRecognition()
            }
        }
    }

    private func rms(_ buffer: AVAudioPCMBuffer) -> Float {
        guard let data = buffer.floatChannelData?[0] else { return 0 }
        let frames = Int(buffer.frameLength)
        if frames == 0 { return 0 }
        var sum: Float = 0
        for i in 0..<frames {
            let v = data[i]
            sum += v * v
        }
        let value = sqrt(sum / Float(frames))
        return min(1, value * 14)
    }
}
