import Foundation

struct EditSettings: Codable, Sendable {
    var dimension: VideoDimension
    var trimStart: Double
    var trimEnd: Double?
    var magicEditLength: MagicEditLength?
    var subtitles: [SubtitleEntry]

    init(
        dimension: VideoDimension = .tikTok,
        trimStart: Double = 0,
        trimEnd: Double? = nil,
        magicEditLength: MagicEditLength? = nil,
        subtitles: [SubtitleEntry] = []
    ) {
        self.dimension = dimension
        self.trimStart = trimStart
        self.trimEnd = trimEnd
        self.magicEditLength = magicEditLength
        self.subtitles = subtitles
    }
}

enum MagicEditLength: String, CaseIterable, Codable, Sendable {
    case short
    case medium
    case large
    case keepOriginal

    var label: String {
        switch self {
        case .short: "Short"
        case .medium: "Medium"
        case .large: "Large"
        case .keepOriginal: "Original"
        }
    }

    var subtitle: String {
        switch self {
        case .short: "15–30 sec"
        case .medium: "30–60 sec"
        case .large: "60–90 sec"
        case .keepOriginal: "Full length"
        }
    }

    var maxDurationSeconds: Double? {
        switch self {
        case .short: 30
        case .medium: 60
        case .large: 90
        case .keepOriginal: nil
        }
    }

    var trimsVideo: Bool {
        self != .keepOriginal
    }
}
