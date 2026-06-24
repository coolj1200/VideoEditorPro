import AVFoundation

actor VideoProcessingService {
    func trimVideo(
        sourceURL: URL,
        startTime: CMTime,
        endTime: CMTime,
        to outputURL: URL
    ) async throws -> URL {
        let asset = AVURLAsset(url: sourceURL)
        guard let exporter = AVAssetExportSession(
            asset: asset,
            presetName: AVAssetExportPresetHighestQuality
        ) else {
            throw VideoError.exportFailed
        }

        let timeRange = CMTimeRange(start: startTime, end: endTime)
        exporter.timeRange = timeRange
        exporter.outputURL = outputURL
        exporter.outputFileType = .mp4

        await exporter.export()

        guard exporter.status == .completed else {
            throw VideoError.exportFailed
        }

        return outputURL
    }

    func resizeVideo(
        sourceURL: URL,
        to dimension: VideoDimension,
        outputURL: URL
    ) async throws -> URL {
        let asset = AVURLAsset(url: sourceURL)
        let composition = AVMutableComposition()
        let duration = try await asset.load(.duration)

        guard let sourceVideo = try await asset.loadTracks(withMediaType: .video).first,
              let compositionVideo = composition.addMutableTrack(
                withMediaType: .video,
                preferredTrackID: kCMPersistentTrackID_Invalid
              ) else {
            throw VideoError.noVideoTrack
        }

        try compositionVideo.insertTimeRange(
            CMTimeRange(start: .zero, duration: duration),
            of: sourceVideo,
            at: .zero
        )

        if let sourceAudio = try await asset.loadTracks(withMediaType: .audio).first,
           let compositionAudio = composition.addMutableTrack(
            withMediaType: .audio,
            preferredTrackID: kCMPersistentTrackID_Invalid
           ) {
            try compositionAudio.insertTimeRange(
                CMTimeRange(start: .zero, duration: duration),
                of: sourceAudio,
                at: .zero
            )
        }

        let renderSize = dimension.renderSize
        let naturalSize = try await sourceVideo.load(.naturalSize)
        let transform = sourceVideo.preferredTransform

        let layerInstruction = AVMutableVideoCompositionLayerInstruction(assetTrack: compositionVideo)
        let scaleX = renderSize.width / naturalSize.width
        let scaleY = renderSize.height / naturalSize.height
        let scale = max(scaleX, scaleY)
        var finalTransform = transform.concatenating(CGAffineTransform(scaleX: scale, y: scale))

        let scaledWidth = naturalSize.width * scale
        let scaledHeight = naturalSize.height * scale
        let xOffset = (renderSize.width - scaledWidth) / 2
        let yOffset = (renderSize.height - scaledHeight) / 2
        finalTransform = finalTransform.concatenating(CGAffineTransform(translationX: xOffset, y: yOffset))
        layerInstruction.setTransform(finalTransform, at: .zero)

        let videoComposition = AVMutableVideoComposition()
        videoComposition.renderSize = renderSize
        videoComposition.frameDuration = CMTime(value: 1, timescale: 30)

        let instruction = AVMutableVideoCompositionInstruction()
        instruction.timeRange = CMTimeRange(start: .zero, duration: duration)
        instruction.layerInstructions = [layerInstruction]
        videoComposition.instructions = [instruction]

        guard let exporter = AVAssetExportSession(
            asset: composition,
            presetName: AVAssetExportPresetHighestQuality
        ) else {
            throw VideoError.exportFailed
        }

        exporter.videoComposition = videoComposition
        exporter.outputURL = outputURL
        exporter.outputFileType = .mp4

        await exporter.export()

        guard exporter.status == .completed else {
            throw VideoError.exportFailed
        }

        return outputURL
    }

    func applyTimeRanges(
        sourceURL: URL,
        keeping ranges: [CMTimeRange],
        outputURL: URL
    ) async throws -> URL {
        let asset = AVURLAsset(url: sourceURL)
        let composition = AVMutableComposition()

        guard let sourceVideo = try await asset.loadTracks(withMediaType: .video).first,
              let compositionVideo = composition.addMutableTrack(
                withMediaType: .video,
                preferredTrackID: kCMPersistentTrackID_Invalid
              ) else {
            throw VideoError.noVideoTrack
        }

        var insertTime = CMTime.zero
        for range in ranges where range.duration.secondsValue > 0.01 {
            try compositionVideo.insertTimeRange(range, of: sourceVideo, at: insertTime)
            insertTime = CMTimeAdd(insertTime, range.duration)
        }

        guard insertTime.secondsValue > 0 else {
            throw VideoError.exportFailed
        }

        if let sourceAudio = try await asset.loadTracks(withMediaType: .audio).first,
           let compositionAudio = composition.addMutableTrack(
            withMediaType: .audio,
            preferredTrackID: kCMPersistentTrackID_Invalid
           ) {
            var audioInsert = CMTime.zero
            for range in ranges where range.duration.secondsValue > 0.01 {
                try compositionAudio.insertTimeRange(range, of: sourceAudio, at: audioInsert)
                audioInsert = CMTimeAdd(audioInsert, range.duration)
            }
        }

        guard let exporter = AVAssetExportSession(
            asset: composition,
            presetName: AVAssetExportPresetHighestQuality
        ) else {
            throw VideoError.exportFailed
        }

        exporter.outputURL = outputURL
        exporter.outputFileType = .mp4
        await exporter.export()

        guard exporter.status == .completed else {
            throw VideoError.exportFailed
        }

        return outputURL
    }
}
