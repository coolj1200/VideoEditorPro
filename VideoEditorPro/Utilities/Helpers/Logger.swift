import Foundation
import os

enum AppLogger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.videosnip"

    static let video = Logger(subsystem: subsystem, category: "video")
    static let subscription = Logger(subsystem: subsystem, category: "subscription")
    static let analytics = Logger(subsystem: subsystem, category: "analytics")
}
