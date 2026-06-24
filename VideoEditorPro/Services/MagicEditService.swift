import AVFoundation

actor MagicEditService {
    func analyzeVideo(
        asset: AVAsset,
        targetLength: MagicEditLength
    ) async throws -> [CMTimeRange] {
        guard targetLength.trimsVideo, let maxSeconds = targetLength.maxDurationSeconds else {
            let duration = try await asset.load(.duration)
            return [CMTimeRange(start: .zero, duration: duration)]
        }

        let duration = try await asset.load(.duration)
        let maxDuration = CMTime(seconds: maxSeconds, preferredTimescale: 600)

        if duration <= maxDuration {
            return [CMTimeRange(start: .zero, duration: duration)]
        }

        let sceneChanges = try await detectSceneChanges(asset: asset)
        let silentRanges = try await detectSilence(asset: asset)
        return calculateOptimalCuts(
            totalDuration: duration,
            sceneChanges: sceneChanges,
            silentRanges: silentRanges,
            maxDuration: maxDuration
        )
    }

    private func detectSceneChanges(asset: AVAsset) async throws -> [CMTime] {
        let duration = try await asset.load(.duration)
        let seconds = duration.secondsValue
        guard seconds > 0 else { return [] }

        var changes: [CMTime] = [CMTime.zero]
        let interval = min(5.0, seconds / 6)
        var t = interval
        while t < seconds {
            changes.append(CMTime(seconds: t, preferredTimescale: 600))
            t += interval
        }
        changes.append(duration)
        return changes
    }

    private func detectSilence(asset: AVAsset) async throws -> [CMTimeRange] {
        []
    }

    private func calculateOptimalCuts(
        totalDuration: CMTime,
        sceneChanges: [CMTime],
        silentRanges: [CMTimeRange],
        maxDuration: CMTime
    ) -> [CMTimeRange] {
        var segments: [CMTimeRange] = []
        let sortedChanges = sceneChanges.sorted { $0.secondsValue < $1.secondsValue }

        for index in 0..<(sortedChanges.count - 1) {
            let start = sortedChanges[index]
            let end = sortedChanges[index + 1]
            let range = CMTimeRange(start: start, end: end)
            if range.duration.secondsValue > 0.25 {
                segments.append(range)
            }
        }

        var kept: [CMTimeRange] = []
        var accumulated = CMTime.zero
        for segment in segments {
            if CMTimeAdd(accumulated, segment.duration) <= maxDuration {
                kept.append(segment)
                accumulated = CMTimeAdd(accumulated, segment.duration)
            } else {
                break
            }
        }

        if kept.isEmpty {
            return [CMTimeRange(start: .zero, duration: maxDuration)]
        }
        return kept
    }
}
