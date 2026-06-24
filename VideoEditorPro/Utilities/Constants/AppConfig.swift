import AVFoundation

enum AppConfig {
    static let appDisplayName = "VideoSnip"
    static let freeMaxVideosPerDay = 1
    static let freeMaxDurationSeconds: Double = 30

    static var freeMaxDuration: CMTime {
        CMTime(seconds: freeMaxDurationSeconds, preferredTimescale: 600)
    }

    static let freeEnabledFeatures: Set<Feature> = [
        .basicTrim,
        .dimensionSelect,
        .onDeviceSceneDetection,
        .onDeviceSpeechToText,
        .manualSubtitles,
        .basicExport
    ]

    static let proEnabledFeatures: Set<Feature> = [
        .basicTrim,
        .dimensionSelect,
        .advancedSceneDetection,
        .claudeAIEnhancement,
        .elevenLabsTTS,
        .advancedExport,
        .unlimitedEdits,
        .noAds
    ]

    enum Feature: String, Hashable, CaseIterable {
        case basicTrim
        case dimensionSelect
        case onDeviceSceneDetection
        case advancedSceneDetection
        case onDeviceSpeechToText
        case manualSubtitles
        case claudeAIEnhancement
        case elevenLabsTTS
        case basicExport
        case advancedExport
        case unlimitedEdits
        case noAds
    }

    static let proPrice = "9.99"
    static let proCurrency = "USD"
    static let proBillingCycle = "month"
    static let revenueCatAPIKey = "YOUR_REVENUECAT_API_KEY"
    static let revenueCatProEntitlement = "pro"

    // Google AdMob (mobile ads — use AdMob, not AdSense, on iOS)
    /// Replace with your AdMob app ID from https://admob.google.com
    static let admobAppID = "ca-app-pub-3940256099942544~1458002511"
    /// Test interstitial — replace with your production unit before release
    static let admobExportInterstitialUnitID = "ca-app-pub-3940256099942544/4411468910"
    static let exportAdMinimumDisplaySeconds: Double = 5
}

enum FreeTierStatus {
    case available
    case usedToday
    case upgradeToUnlimited
}
