@preconcurrency import Speech
import Foundation

class SpeechRecognitionService {
    static let shared = SpeechRecognitionService()

    func ensureAuthorized() async -> Bool {
        let status = SFSpeechRecognizer.authorizationStatus()
        if status == .authorized { return true }
        if status == .denied || status == .restricted { return false }

        // Request authorization
        return await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { newStatus in
                continuation.resume(returning: newStatus == .authorized)
            }
        }
    }

    func transcribe(audioURL: URL) async throws -> String {
        guard await ensureAuthorized() else {
            throw SpeechError.notAuthorized
        }

        // Verify audio file exists and has content
        let attrs = try? FileManager.default.attributesOfItem(atPath: audioURL.path)
        let fileSize = attrs?[.size] as? Int64 ?? 0
        guard fileSize > 0 else {
            print("[Transcribe] Audio file missing or empty: \(audioURL.path) (size: \(fileSize))")
            throw SpeechError.transcriptionFailed
        }
        print("[Transcribe] Audio file size: \(fileSize) bytes")

        // Try Chinese first, fall back to English on error or empty result
        do {
            let result = try await transcribeWithLanguage(audioURL: audioURL, locale: Locale(identifier: "zh-Hans"))
            if !result.isEmpty {
                return result
            }
            print("[Transcribe] Chinese returned empty, trying English")
        } catch {
            print("[Transcribe] Chinese failed: \(error.localizedDescription), trying English")
        }

        return try await transcribeWithLanguage(audioURL: audioURL, locale: Locale(identifier: "en-US"))
    }

    private func transcribeWithLanguage(audioURL: URL, locale: Locale) async throws -> String {
        guard let recognizer = SFSpeechRecognizer(locale: locale), recognizer.isAvailable else {
            print("[Transcribe] Recognizer unavailable for locale: \(locale.identifier)")
            throw SpeechError.recognizerUnavailable
        }

        let request = SFSpeechURLRecognitionRequest(url: audioURL)
        request.shouldReportPartialResults = false
        request.requiresOnDeviceRecognition = false

        return try await withCheckedThrowingContinuation { continuation in
            var hasResumed = false
            var bestPartialResult: String = ""

            let task = recognizer.recognitionTask(with: request) { result, error in
                guard !hasResumed else { return }

                // Capture partial results as fallback
                if let result = result {
                    bestPartialResult = result.bestTranscription.formattedString

                    if result.isFinal {
                        hasResumed = true
                        continuation.resume(returning: result.bestTranscription.formattedString)
                        return
                    }
                }

                if let error = error {
                    hasResumed = true
                    // If we got partial results before the error, use them
                    if !bestPartialResult.isEmpty {
                        print("[Transcribe] Error after partial results, using partial: \(bestPartialResult.prefix(30))...")
                        continuation.resume(returning: bestPartialResult)
                    } else {
                        print("[Transcribe] Recognition error (\(locale.identifier)): \(error.localizedDescription)")
                        continuation.resume(throwing: error)
                    }
                    return
                }
            }

            // Timeout safety: if no final callback after 15s, use partial result or empty
            DispatchQueue.global().asyncAfter(deadline: .now() + 15) {
                guard !hasResumed else { return }
                hasResumed = true
                task.cancel()
                if !bestPartialResult.isEmpty {
                    print("[Transcribe] Timeout, using partial result: \(bestPartialResult.prefix(30))...")
                    continuation.resume(returning: bestPartialResult)
                } else {
                    print("[Transcribe] Timeout with no results for locale: \(locale.identifier)")
                    continuation.resume(returning: "")
                }
            }
        }
    }

    func detectLanguage(text: String) -> String {
        let tagger = NSLinguisticTagger(tagSchemes: [.language], options: 0)
        tagger.string = text
        return tagger.dominantLanguage ?? "zh-Hans"
    }
}

enum SpeechError: LocalizedError {
    case notAuthorized
    case recognizerUnavailable
    case transcriptionFailed

    var errorDescription: String? {
        switch self {
        case .notAuthorized: return "语音识别未授权"
        case .recognizerUnavailable: return "语音识别不可用"
        case .transcriptionFailed: return "转写失败"
        }
    }
}
