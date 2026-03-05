import AVFoundation
import Combine

class AudioRecorderService: ObservableObject {
    static let shared = AudioRecorderService()

    @Published var isRecording = false
    @Published var audioLevels: [CGFloat] = Array(repeating: 0.1, count: 7)
    @Published var duration: TimeInterval = 0

    private var audioEngine: AVAudioEngine?
    private var audioFile: AVAudioFile?
    private var durationTimer: Timer?
    private var currentFileURL: URL?
    private var levelBuffer: [CGFloat] = []

    var currentAudioFileURL: URL? { currentFileURL }

    func startRecording() throws {
        let engine = AVAudioEngine()
        let inputNode = engine.inputNode
        let format = inputNode.outputFormat(forBus: 0)

        guard format.sampleRate > 0 else {
            throw RecordingError.noMicrophone
        }

        let recordId = UUID()
        let fileURL = PersistenceService.shared.audioFilePath(for: recordId)
        currentFileURL = fileURL

        // Create audio file for recording - use a compatible format
        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatMPEG4AAC,
            AVSampleRateKey: format.sampleRate,
            AVNumberOfChannelsKey: format.channelCount,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        let outputFormat = AVAudioFormat(settings: settings)!
        audioFile = try AVAudioFile(forWriting: fileURL, settings: outputFormat.settings)

        // Install tap to capture audio and levels
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            guard let self = self else { return }

            // Write to file
            do {
                try self.audioFile?.write(from: buffer)
            } catch {
                print("[AudioRecorder] Write error: \(error)")
            }

            // Calculate audio level
            let level = self.calculateLevel(buffer: buffer)
            DispatchQueue.main.async {
                self.levelBuffer.append(level)
                if self.levelBuffer.count >= 7 {
                    self.audioLevels = Array(self.levelBuffer.suffix(7))
                } else {
                    // Shift existing and add new
                    var newLevels = self.audioLevels
                    newLevels.removeFirst()
                    newLevels.append(level)
                    self.audioLevels = newLevels
                }
            }
        }

        try engine.start()
        audioEngine = engine
        isRecording = true
        duration = 0

        // Duration timer
        durationTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.duration += 1
        }
    }

    func stopRecording() -> (url: URL, duration: TimeInterval)? {
        durationTimer?.invalidate()
        durationTimer = nil

        // Remove tap first to stop callbacks, then stop engine
        audioEngine?.inputNode.removeTap(onBus: 0)
        audioEngine?.stop()
        audioEngine = nil

        // Close the audio file (dealloc flushes remaining data)
        let file = audioFile
        audioFile = nil
        _ = file // ensure dealloc happens here

        isRecording = false
        let finalDuration = duration
        audioLevels = Array(repeating: 0.1, count: 7)

        guard let url = currentFileURL else {
            print("[AudioRecorder] stopRecording: no file URL")
            return nil
        }
        currentFileURL = nil

        // Verify the file was actually written
        let fileSize = (try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int64) ?? 0
        print("[AudioRecorder] Stopped. File: \(url.lastPathComponent), size: \(fileSize) bytes, duration: \(finalDuration)s")

        if fileSize == 0 {
            print("[AudioRecorder] WARNING: Audio file is empty!")
        }

        return (url, finalDuration)
    }

    private func calculateLevel(buffer: AVAudioPCMBuffer) -> CGFloat {
        guard let channelData = buffer.floatChannelData?[0] else { return 0.1 }
        let frameLength = Int(buffer.frameLength)
        var sum: Float = 0
        for i in 0..<frameLength {
            sum += abs(channelData[i])
        }
        let avg = sum / Float(frameLength)
        // Convert to 0-1 range with some amplification
        let normalized = min(CGFloat(avg) * 5.0, 1.0)
        return max(normalized, 0.05)
    }
}

enum RecordingError: LocalizedError {
    case noMicrophone

    var errorDescription: String? {
        switch self {
        case .noMicrophone: return "无法访问麦克风"
        }
    }
}
