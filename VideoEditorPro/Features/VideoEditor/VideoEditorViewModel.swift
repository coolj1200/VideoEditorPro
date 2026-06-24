import AVFoundation
import Foundation

@MainActor
@Observable
final class VideoEditorViewModel {
    let videoURL: URL
    var selectedDimension: VideoDimension = .tikTok
    var selectedLength: MagicEditLength?
    var subtitles: [SubtitleEntry] = []
    var editSettings = EditSettings()
    var isAnalyzing = false
    var magicEditPreviewDuration: Double?
    var processedVideoURL: URL?
    var errorMessage: String?
    var sourceDurationSeconds: Double = 0

    private let magicEditService = MagicEditService()
    private let videoProcessor = VideoProcessingService()

    init(videoURL: URL) {
        self.videoURL = videoURL
        self.processedVideoURL = videoURL
        Task { await loadSourceDuration() }
    }

    var finalVideoURL: URL {
        processedVideoURL ?? videoURL
    }

    var previewURL: URL {
        finalVideoURL
    }

    func loadSourceDuration() async {
        let asset = AVURLAsset(url: videoURL)
        sourceDurationSeconds = await asset.durationSeconds()
    }

    func applyMagicEdit(length: MagicEditLength) {
        selectedLength = length
        editSettings.magicEditLength = length

        if length == .keepOriginal {
            processedVideoURL = videoURL
            magicEditPreviewDuration = sourceDurationSeconds
            return
        }

        isAnalyzing = true
        magicEditPreviewDuration = nil

        Task {
            do {
                let asset = AVURLAsset(url: videoURL)
                let ranges = try await magicEditService.analyzeVideo(asset: asset, targetLength: length)
                let output = FileManager.default.uniqueVideoURL(prefix: "magic")
                let url = try await videoProcessor.applyTimeRanges(
                    sourceURL: videoURL,
                    keeping: ranges,
                    outputURL: output
                )
                processedVideoURL = url
                magicEditPreviewDuration = await AVURLAsset(url: url).durationSeconds()
            } catch {
                errorMessage = error.localizedDescription
            }
            isAnalyzing = false
        }
    }
}
