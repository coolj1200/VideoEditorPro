import AVFoundation

enum VideoError: LocalizedError {
    case exportFailed
    case noVideoTrack
    case invalidDuration

    var errorDescription: String? {
        switch self {
        case .exportFailed: "Video export failed."
        case .noVideoTrack: "No video track found."
        case .invalidDuration: "Video duration is invalid."
        }
    }
}

extension AVAsset {
    func durationSeconds() async -> Double {
        let duration = try? await load(.duration)
        return duration?.seconds ?? 0
    }
}

extension CMTime {
    var secondsValue: Double {
        CMTimeGetSeconds(self)
    }
}
