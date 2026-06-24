import Foundation

@MainActor
@Observable
final class LibraryViewModel {
    var videos: [VideoMetadata] = []

    func load(from storage: StorageService) {
        videos = storage.fetchAllVideos()
    }

    func delete(_ video: VideoMetadata, storage: StorageService) {
        storage.deleteVideo(video)
        videos.removeAll { $0.id == video.id }
    }
}
