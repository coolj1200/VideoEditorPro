import AVFoundation
import Speech

enum SpeechError: LocalizedError {
    case noAudioTrack
    case recognizerNotAvailable
    case exportFailed
    case transcriptionFailed
    case permissionDenied
    case timedOut

    var errorDescription: String? {
        switch self {
        case .noAudioTrack: "This video has no audio track."
        case .recognizerNotAvailable: "Speech recognition is not available."
        case .exportFailed: "Could not extract audio."
        case .transcriptionFailed: "Transcription failed."
        case .permissionDenied: "Speech recognition permission denied."
        case .timedOut: "Transcription timed out. Try a shorter clip."
        }
    }
}

@MainActor
@Observable
final class SpeechToTextService {
    var isTranscribing = false
    var transcript = ""
    var error: Error?

    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))

    func requestAuthorization() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }

    func transcribeAudio(from videoURL: URL) async throws -> [SubtitleEntry] {
        guard await requestAuthorization() else {
            throw SpeechError.permissionDenied
        }

        isTranscribing = true
        error = nil
        defer { isTranscribing = false }

        let audioURL = try await extractAudio(from: videoURL)
        defer { try? FileManager.default.removeItem(at: audioURL) }

        let text = try await performTranscription(audioURL: audioURL)
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw SpeechError.transcriptionFailed
        }
        transcript = text
        return parseTranscriptWithTiming(text)
    }

    private func performTranscription(audioURL: URL) async throws -> String {
        guard let recognizer = speechRecognizer, recognizer.isAvailable else {
            throw SpeechError.recognizerNotAvailable
        }

        let request = SFSpeechURLRecognitionRequest(url: audioURL)
        request.shouldReportPartialResults = false
        if #available(iOS 13, *) {
            request.requiresOnDeviceRecognition = recognizer.supportsOnDeviceRecognition
        }

        return try await withCheckedThrowingContinuation { continuation in
            final class ResumeGuard: @unchecked Sendable {
                private let lock = NSLock()
                private var resumed = false
                func resumeOnce(_ action: () -> Void) {
                    lock.lock()
                    defer { lock.unlock() }
                    guard !resumed else { return }
                    resumed = true
                    action()
                }
            }

            let guardBox = ResumeGuard()
            var recognitionTask: SFSpeechRecognitionTask?

            recognitionTask = recognizer.recognitionTask(with: request) { result, taskError in
                if let taskError {
                    guardBox.resumeOnce { continuation.resume(throwing: taskError) }
                    return
                }
                guard let result else { return }
                if result.isFinal {
                    recognitionTask?.cancel()
                    guardBox.resumeOnce {
                        continuation.resume(returning: result.bestTranscription.formattedString)
                    }
                }
            }
        }
    }

    private func extractAudio(from videoURL: URL) async throws -> URL {
        let asset = AVURLAsset(url: videoURL)
        let tracks = try await asset.loadTracks(withMediaType: .audio)
        guard !tracks.isEmpty else { throw SpeechError.noAudioTrack }

        let outputURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("audio_\(UUID().uuidString).m4a")

        guard let exporter = AVAssetExportSession(
            asset: asset,
            presetName: AVAssetExportPresetAppleM4A
        ) else {
            throw SpeechError.exportFailed
        }

        exporter.outputURL = outputURL
        exporter.outputFileType = .m4a

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            exporter.exportAsynchronously {
                continuation.resume()
            }
        }

        guard exporter.status == .completed else {
            throw SpeechError.exportFailed
        }

        return outputURL
    }

    private func parseTranscriptWithTiming(_ transcript: String) -> [SubtitleEntry] {
        let words = transcript.split(separator: " ").map(String.init)
        guard !words.isEmpty else { return [] }

        let wordsPerSecond = 2.5
        var subtitles: [SubtitleEntry] = []
        var currentTime = 0.0
        var chunk: [String] = []

        for word in words {
            chunk.append(word)
            if chunk.count >= 10 {
                let text = chunk.joined(separator: " ")
                let duration = Double(chunk.count) / wordsPerSecond
                let start = currentTime
                currentTime += duration
                subtitles.append(SubtitleEntry(text: text, startTime: start, endTime: currentTime))
                chunk = []
            }
        }

        if !chunk.isEmpty {
            let text = chunk.joined(separator: " ")
            let duration = Double(chunk.count) / wordsPerSecond
            subtitles.append(SubtitleEntry(text: text, startTime: currentTime, endTime: currentTime + duration))
        }

        return subtitles
    }
}
