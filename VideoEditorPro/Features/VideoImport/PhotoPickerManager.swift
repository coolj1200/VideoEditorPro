import PhotosUI
import SwiftUI

@MainActor
@Observable
final class PhotoPickerManager {
    var isLoading = false
    var errorMessage: String?

    func loadVideoURL(from selectedItem: PhotosPickerItem?) async -> URL? {
        guard let selectedItem else { return nil }
        isLoading = true
        defer { isLoading = false }

        do {
            if let movie = try await selectedItem.loadTransferable(type: VideoFileTransferable.self) {
                let stored = try FileManager.default.copyToAppStorage(from: movie.url)
                return stored
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        return nil
    }
}

struct VideoFileTransferable: Transferable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { video in
            SentTransferredFile(video.url)
        } importing: { received in
            let copy = FileManager.default.uniqueVideoURL(prefix: "import")
            try FileManager.default.copyItem(at: received.file, to: copy)
            return Self(url: copy)
        }
    }
}
