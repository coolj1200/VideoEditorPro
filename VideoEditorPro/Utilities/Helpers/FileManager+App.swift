import Foundation

extension FileManager {
    var appVideosDirectory: URL {
        let url = urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Videos", isDirectory: true)
        if !fileExists(atPath: url.path) {
            try? createDirectory(at: url, withIntermediateDirectories: true)
        }
        return url
    }

    var appTempVideosDirectory: URL {
        let url = temporaryDirectory.appendingPathComponent("VideoSnip", isDirectory: true)
        if !fileExists(atPath: url.path) {
            try? createDirectory(at: url, withIntermediateDirectories: true)
        }
        return url
    }

    func uniqueVideoURL(prefix: String = "clip") -> URL {
        appTempVideosDirectory.appendingPathComponent("\(prefix)_\(UUID().uuidString).mp4")
    }

    func copyToAppStorage(from source: URL) throws -> URL {
        let destination = appVideosDirectory.appendingPathComponent(source.lastPathComponent)
        if fileExists(atPath: destination.path) {
            try removeItem(at: destination)
        }
        try copyItem(at: source, to: destination)
        return destination
    }

    func cleanupTempVideos() {
        guard let files = try? contentsOfDirectory(at: appTempVideosDirectory, includingPropertiesForKeys: nil) else {
            return
        }
        for file in files {
            try? removeItem(at: file)
        }
    }
}
