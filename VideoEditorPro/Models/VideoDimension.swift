import CoreGraphics

enum VideoDimension: String, CaseIterable, Codable, Sendable {
    case tikTok = "TikTok (9:16)"
    case youtubeShorts = "YouTube Shorts (9:16)"

    var renderSize: CGSize {
        CGSize(width: 1080, height: 1920)
    }

    var aspectLabel: String {
        "9:16"
    }
}
