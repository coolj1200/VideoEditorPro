import Foundation
import os
import SwiftData

@MainActor
@Observable
final class StorageService {
    private let editsCountKey = "videosnip.edits.count"
    private let lastEditDateKey = "videosnip.last.edit.date"
    private let defaults = UserDefaults.standard

    var modelContainer: ModelContainer?
    var modelContext: ModelContext?

    init() {
        do {
            let container = try ModelContainer(for: VideoMetadata.self)
            modelContainer = container
            modelContext = ModelContext(container)
        } catch {
            AppLogger.video.error("SwiftData init failed: \(error.localizedDescription)")
        }
    }

    func getLastEditDate() -> Date? {
        defaults.object(forKey: lastEditDateKey) as? Date
    }

    func getEditsCount(for day: Date) -> Int {
        let storedDay = defaults.object(forKey: lastEditDateKey) as? Date
        guard let storedDay, storedDay.startOfDay == day.startOfDay else { return 0 }
        return defaults.integer(forKey: editsCountKey)
    }

    func recordEdit(date: Date) {
        defaults.set(date, forKey: lastEditDateKey)
        let count = defaults.integer(forKey: editsCountKey)
        defaults.set(count + 1, forKey: editsCountKey)
    }

    func resetEditsCount() {
        defaults.set(0, forKey: editsCountKey)
    }

    func saveVideoMetadata(_ metadata: VideoMetadata) {
        modelContext?.insert(metadata)
        try? modelContext?.save()
    }

    func fetchAllVideos() -> [VideoMetadata] {
        let descriptor = FetchDescriptor<VideoMetadata>(
            sortBy: [SortDescriptor(\.createdDate, order: .reverse)]
        )
        return (try? modelContext?.fetch(descriptor)) ?? []
    }

    func deleteVideo(_ metadata: VideoMetadata) {
        if FileManager.default.fileExists(atPath: metadata.localPath) {
            try? FileManager.default.removeItem(atPath: metadata.localPath)
        }
        modelContext?.delete(metadata)
        try? modelContext?.save()
    }
}
