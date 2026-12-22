import Foundation
import SwiftUI
import AVFoundation
import UIKit

/// Front-camera session + movie recording for Selfie mode.
final class CameraController: NSObject, ObservableObject, AVCaptureFileOutputRecordingDelegate {
    let session = AVCaptureSession()
    @Published var isRecording = false
    @Published var recordingURL: URL?
    @Published var errorText: String?
    @Published var torchAvailable = false

    private let movieOutput = AVCaptureMovieFileOutput()
    private var configured = false
    private var focusLocked = false
    private let queue = DispatchQueue(label: "com.twotouch.teleprompter.camera")

    func prepare() {
        if configured { return }
        let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front)
            ?? AVCaptureDevice.default(for: .video)
        guard let device else {
            errorText = "カメラを利用できません。"
            return
        }
        do {
            let input = try AVCaptureDeviceInput(device: device)
            session.beginConfiguration()
            if session.canSetSessionPreset(.high) {
                session.sessionPreset = .high
            }
            if session.canAddInput(input) {
                session.addInput(input)
            } else {
                errorText = "カメラ入力を追加できませんでした。"
                session.commitConfiguration()
                return
            }
            if session.canAddOutput(movieOutput) {
                session.addOutput(movieOutput)
            }
            session.commitConfiguration()
            configured = true
        } catch {
            errorText = "カメラを開始できませんでした。"
        }
    }

    func start() {
        prepare()
        let s = session
        queue.async {
            if !s.isRunning {
                s.startRunning()
            }
        }
    }

    func stop() {
        if isRecording {
            movieOutput.stopRecording()
        }
        let s = session
        queue.async {
            if s.isRunning {
                s.stopRunning()
            }
        }
    }

    func startRecording() {
        guard configured, !isRecording else { return }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("take-\(UUID().uuidString).mov")
        recordingURL = nil
        isRecording = true
        queue.async { [weak self] in
            guard let self else { return }
            self.movieOutput.startRecording(to: url, recordingDelegate: self)
        }
    }

    func stopRecording() {
        guard isRecording else { return }
        movieOutput.stopRecording()
    }

    func focus(at devicePoint: CGPoint) {
        guard let device = (session.inputs.first as? AVCaptureDeviceInput)?.device else { return }
        do {
            try device.lockForConfiguration()
            if device.isFocusPointOfInterestSupported {
                device.focusPointOfInterest = devicePoint
                if device.isFocusModeSupported(.autoFocus) {
                    device.focusMode = .autoFocus
                }
            }
            if device.isExposurePointOfInterestSupported {
                device.exposurePointOfInterest = devicePoint
                if device.isExposureModeSupported(.autoExpose) {
                    device.exposureMode = .autoExpose
                }
            }
            device.unlockForConfiguration()
        } catch {
            // ignore focus errors
        }
    }

    func toggleFocusLock() {
        guard let device = (session.inputs.first as? AVCaptureDeviceInput)?.device else { return }
        do {
            try device.lockForConfiguration()
            focusLocked.toggle()
            if device.isFocusModeSupported(focusLocked ? .locked : .continuousAutoFocus) {
                device.focusMode = focusLocked ? .locked : .continuousAutoFocus
            }
            if device.isExposureModeSupported(focusLocked ? .locked : .continuousAutoExposure) {
                device.exposureMode = focusLocked ? .locked : .continuousAutoExposure
            }
            device.unlockForConfiguration()
        } catch {
            // ignore lock errors
        }
    }

    func fileOutput(
        _ output: AVCaptureFileOutput,
        didFinishRecordingTo outputFileURL: URL,
        from connections: [AVCaptureConnection],
        error: Error?
    ) {
        DispatchQueue.main.async {
            self.isRecording = false
            if let error {
                self.errorText = "録画に失敗しました: \(error.localizedDescription)"
                try? FileManager.default.removeItem(at: outputFileURL)
                return
            }
            self.recordingURL = outputFileURL
        }
    }
}

/// UIView hosting the camera preview layer with tap-to-focus.
struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession
    let onTap: (CGPoint) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .black
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        layer.frame = view.bounds
        view.layer.addSublayer(layer)
        context.coordinator.previewLayer = layer
        context.coordinator.view = view
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        view.addGestureRecognizer(tap)
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.previewLayer?.frame = uiView.bounds
    }

    final class Coordinator: NSObject {
        var parent: CameraPreviewView
        var previewLayer: AVCaptureVideoPreviewLayer?
        weak var view: UIView?

        init(_ parent: CameraPreviewView) {
            self.parent = parent
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view, let layer = previewLayer else { return }
            let point = gesture.location(in: view)
            let devicePoint = layer.captureDevicePointConverted(fromLayerPoint: point)
            parent.onTap(devicePoint)
        }
    }
}
