import AVFoundation
import Speech
import Cocoa

class PermissionService: ObservableObject {
    static let shared = PermissionService()

    @Published var microphoneGranted: Bool = false
    @Published var speechRecognitionGranted: Bool = false
    @Published var accessibilityGranted: Bool = false

    private var accessibilityTimer: Timer?

    init() {
        checkMicrophone()
        checkAccessibility()
    }

    func refreshAll() {
        checkMicrophone()
        checkSpeechRecognition()
        checkAccessibility()
    }

    // MARK: - Microphone

    func checkMicrophone() {
        // AVAudioEngine input node check is the most reliable way on macOS
        // since AVCaptureDevice/AVAudioApplication APIs may not reflect
        // permissions granted through AVAudioEngine usage.
        let engine = AVAudioEngine()
        let format = engine.inputNode.outputFormat(forBus: 0)
        microphoneGranted = format.sampleRate > 0
    }

    /// Request microphone permission by attempting to start audio capture
    func requestMicrophone(completion: @escaping (Bool) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let engine = AVAudioEngine()
            let inputNode = engine.inputNode
            let format = inputNode.outputFormat(forBus: 0)

            guard format.sampleRate > 0 else {
                DispatchQueue.main.async {
                    self?.microphoneGranted = false
                    completion(false)
                }
                return
            }

            do {
                // Installing a tap and starting the engine will trigger
                // the macOS microphone permission dialog for the first time
                inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { _, _ in }
                try engine.start()

                // Brief capture to register the permission
                Thread.sleep(forTimeInterval: 0.5)

                inputNode.removeTap(onBus: 0)
                engine.stop()

                DispatchQueue.main.async {
                    self?.microphoneGranted = true
                    completion(true)
                }
            } catch {
                DispatchQueue.main.async {
                    self?.microphoneGranted = false
                    completion(false)
                }
            }
        }
    }

    // MARK: - Speech Recognition

    func checkSpeechRecognition() {
        switch SFSpeechRecognizer.authorizationStatus() {
        case .authorized:
            speechRecognitionGranted = true
        default:
            speechRecognitionGranted = false
        }
    }

    func requestSpeechRecognition(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            DispatchQueue.main.async {
                let granted = status == .authorized
                self?.speechRecognitionGranted = granted
                completion(granted)
            }
        }
    }

    // MARK: - Accessibility

    func checkAccessibility() {
        accessibilityGranted = AXIsProcessTrusted()
    }

    func requestAccessibility() {
        // Prompt the system dialog and open System Settings
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        let options = [key: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
        startAccessibilityPolling()
    }

    func openAccessibilitySettings() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
        startAccessibilityPolling()
    }

    func openMicrophoneSettings() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone")!)
    }

    func startAccessibilityPolling() {
        accessibilityTimer?.invalidate()
        accessibilityTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            let trusted = AXIsProcessTrusted()
            DispatchQueue.main.async {
                self?.accessibilityGranted = trusted
                if trusted {
                    timer.invalidate()
                    self?.accessibilityTimer = nil
                }
            }
        }
    }

    func stopAccessibilityPolling() {
        accessibilityTimer?.invalidate()
        accessibilityTimer = nil
    }
}
