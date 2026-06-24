import AVFoundation
import Photos
import UIKit

enum ExportError: LocalizedError {
    case failed
    case photoLibraryDenied

    var errorDescription: String? {
        switch self {
        case .failed: "Export failed."
        case .photoLibraryDenied: "Photo library access denied."
        }
    }
}

actor ExportService {
    func exportToPhotos(videoURL: URL) async throws {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else {
            throw ExportError.photoLibraryDenied
        }

        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: videoURL)
        }
    }

    func exportVideo(
        sourceURL: URL,
        settings: EditSettings,
        isPro: Bool
    ) async throws -> URL {
        let outputURL = FileManager.default.uniqueVideoURL(prefix: "export")
        let processor = VideoProcessingService()

        var workingURL = sourceURL
        if let end = settings.trimEnd, end > settings.trimStart {
            let trimmed = FileManager.default.uniqueVideoURL(prefix: "trim")
            workingURL = try await processor.trimVideo(
                sourceURL: sourceURL,
                startTime: CMTime(seconds: settings.trimStart, preferredTimescale: 600),
                endTime: CMTime(seconds: end, preferredTimescale: 600),
                to: trimmed
            )
        }

        if !isPro {
            let asset = AVURLAsset(url: workingURL)
            let duration = try await asset.load(.duration)
            if duration.secondsValue > AppConfig.freeMaxDurationSeconds {
                let capped = FileManager.default.uniqueVideoURL(prefix: "cap")
                workingURL = try await processor.trimVideo(
                    sourceURL: workingURL,
                    startTime: .zero,
                    endTime: AppConfig.freeMaxDuration,
                    to: capped
                )
            }
        }

        return try await processor.resizeVideo(
            sourceURL: workingURL,
            to: settings.dimension,
            outputURL: outputURL
        )
    }
}
