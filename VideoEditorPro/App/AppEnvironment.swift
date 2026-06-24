import SwiftUI

@MainActor
@Observable
final class AppEnvironment {
    let storage = StorageService()
    let subscription = SubscriptionManager()
    let analytics: AnalyticsService
    let speechService = SpeechToTextService()

    init() {
        analytics = AnalyticsService(storage: storage)
        subscription.configureIfNeeded()
        Task {
            await subscription.checkSubscriptionStatus()
        }
    }
}

private struct AppEnvironmentKey: EnvironmentKey {
    static let defaultValue: AppEnvironment? = nil
}

extension EnvironmentValues {
    var appEnvironment: AppEnvironment? {
        get { self[AppEnvironmentKey.self] }
        set { self[AppEnvironmentKey.self] = newValue }
    }
}

extension View {
    func appEnvironment(_ environment: AppEnvironment) -> some View {
        self.environment(\.appEnvironment, environment)
    }
}
