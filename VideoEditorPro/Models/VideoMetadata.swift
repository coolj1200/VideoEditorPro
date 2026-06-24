import Foundation
import SwiftData

@Model
final class VideoMetadata {
    var id: UUID
    var title: String
    var localPath: String
    var duration: Double
    var createdDate: Date
    var editedDate: Date?
    var dimensionRaw: String
    @Attribute(.externalStorage) var subtitleData: Data?

    var localURL: URL {
        URL(fileURLWithPath: localPath)
    }

    var dimension: VideoDimension {
        get { VideoDimension(rawValue: dimensionRaw) ?? .tikTok }
        set { dimensionRaw = newValue.rawValue }
    }

    var subtitles: [SubtitleEntry] {
        get {
            guard let subtitleData,
                  let decoded = try? JSONDecoder().decode([SubtitleEntry].self, from: subtitleData) else {
                return []
            }
            return decoded
        }
        set {
            subtitleData = try? JSONEncoder().encode(newValue)
        }
    }

    init(
        id: UUID = UUID(),
        title: String,
        localURL: URL,
        duration: Double,
        createdDate: Date = .now,
        editedDate: Date? = nil,
        dimension: VideoDimension = .tikTok,
        subtitles: [SubtitleEntry] = []
    ) {
        self.id = id
        self.title = title
        self.localPath = localURL.path
        self.duration = duration
        self.createdDate = createdDate
        self.editedDate = editedDate
        self.dimensionRaw = dimension.rawValue
        self.subtitles = subtitles
    }
}
