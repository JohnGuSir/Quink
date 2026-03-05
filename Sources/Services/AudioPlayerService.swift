import AVFoundation
import Combine

class AudioPlayerService: ObservableObject {
    static let shared = AudioPlayerService()

    @Published var isPlaying = false
    @Published var currentRecordId: UUID?

    private var audioPlayer: AVAudioPlayer?

    func play(record: Record) {
        guard let path = record.audioFilePath else { return }
        let url = URL(fileURLWithPath: path)
        guard FileManager.default.fileExists(atPath: path) else {
            print("[AudioPlayer] File not found: \(path)")
            return
        }

        // Stop current playback if any
        stop()

        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.delegate = PlaybackDelegate.shared
            PlaybackDelegate.shared.onFinish = { [weak self] in
                DispatchQueue.main.async {
                    self?.isPlaying = false
                    self?.currentRecordId = nil
                }
            }
            audioPlayer?.play()
            isPlaying = true
            currentRecordId = record.id
        } catch {
            print("[AudioPlayer] Error: \(error)")
        }
    }

    func stop() {
        audioPlayer?.stop()
        audioPlayer = nil
        isPlaying = false
        currentRecordId = nil
    }

    func togglePlayback(record: Record) {
        if isPlaying && currentRecordId == record.id {
            stop()
        } else {
            play(record: record)
        }
    }

    var isPlayingRecord: (UUID) -> Bool {
        return { [weak self] id in
            self?.isPlaying == true && self?.currentRecordId == id
        }
    }
}

private class PlaybackDelegate: NSObject, AVAudioPlayerDelegate {
    static let shared = PlaybackDelegate()
    var onFinish: (() -> Void)?

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        onFinish?()
    }
}
