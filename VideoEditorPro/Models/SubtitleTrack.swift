import Foundation

struct SubtitleEntry: Identifiable, Hashable, Codable, Sendable {
    var id: UUID
    var text: String
    var startTime: Double
    var endTime: Double

    init(id: UUID = UUID(), text: String, startTime: Double, endTime: Double) {
        self.id = id
        self.text = text
        self.startTime = startTime
        self.endTime = endTime
    }
}
