import AVFoundation
import Foundation

@MainActor
@Observable
final class ExportViewModel {
    let videoURL: URL
    var settings: EditSettings
    var isExporting = false
    var exportedURL: URL?
    var errorMessage: String?
    var savedToPhotos = false
    var showAdOverlay = false
    var exportPhase: ExportPhase = .idle
    var exportProgress: Double = 0

    private let exportService = ExportService()

    enum ExportPhase {
        case idle
        case showingAd
        case converting
        case completed
        case failed
    }

    init(videoURL: URL, settings: EditSettings) {
        self.videoURL = videoURL
        self.settings = settings
    }

    func beginExportFlow(isPro: Bool) {
        guard exportPhase == .idle else { return }
        if isPro {
            Task { await runExport(isPro: true) }
        } else {
            exportPhase = .showingAd
            showAdOverlay = true
        }
    }

    func adFinished() {
        showAdOverlay = false
        Task { await runExport(isPro: false) }
    }

    func runExport(isPro: Bool) async {
        exportPhase = .converting
        isExporting = true
        exportProgress = 0.1
        errorMessage = nil

        do {
            exportProgress = 0.35
            let url = try await exportService.exportVideo(
                sourceURL: videoURL,
                settings: settings,
                isPro: isPro
            )
            exportProgress = 0.7
            exportedURL = url
            try await exportService.exportToPhotos(videoURL: url)
            exportProgress = 1
            savedToPhotos = true
            exportPhase = .completed
            await saveToLibrary(url: url)
            FileManager.default.cleanupTempVideos()
        } catch {
            errorMessage = error.localizedDescription
            exportPhase = .failed
        }
        isExporting = false
    }

    private func saveToLibrary(url: URL) async {
        let asset = AVURLAsset(url: url)
        let duration = (try? await asset.load(.duration).secondsValue) ?? 0
        let stored = try? FileManager.default.copyToAppStorage(from: url)
        guard let stored else { return }
        let metadata = VideoMetadata(
            title: stored.deletingPathExtension().lastPathComponent,
            localURL: stored,
            duration: duration,
            dimension: settings.dimension,
            subtitles: settings.subtitles
        )
        NotificationCenter.default.post(name: .videoSnipDidExport, object: metadata)
    }
}

extension Notification.Name {
    static let videoSnipDidExport = Notification.Name("videosnip.did.export")
}
