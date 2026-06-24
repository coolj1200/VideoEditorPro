import Foundation

enum SubtitleService {
    static func mergeOverlapping(_ entries: [SubtitleEntry]) -> [SubtitleEntry] {
        guard !entries.isEmpty else { return [] }
        let sorted = entries.sorted { $0.startTime < $1.startTime }
        var merged: [SubtitleEntry] = [sorted[0]]

        for entry in sorted.dropFirst() {
            guard var last = merged.popLast() else { continue }
            if entry.startTime <= last.endTime {
                last.endTime = max(last.endTime, entry.endTime)
                last.text += " " + entry.text
                merged.append(last)
            } else {
                merged.append(last)
                merged.append(entry)
            }
        }
        return merged
    }
}
