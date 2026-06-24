import PhotosUI
import SwiftUI

@MainActor
@Observable
final class VideoImportViewModel {
    var showDocumentPicker = false
    var selectedItem: PhotosPickerItem?
    let pickerManager = PhotoPickerManager()

    func importFromDocument(url: URL) async throws -> URL {
        let accessed = url.startAccessingSecurityScopedResource()
        defer {
            if accessed { url.stopAccessingSecurityScopedResource() }
        }
        return try FileManager.default.copyToAppStorage(from: url)
    }
}
