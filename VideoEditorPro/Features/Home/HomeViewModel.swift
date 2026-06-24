import Foundation

@MainActor
@Observable
final class HomeViewModel {
    var showVideoImport = false
    var showPaywall = false

    func canEdit(isPro: Bool, analytics: AnalyticsService) -> Bool {
        analytics.canEditToday(isPro: isPro)
    }
}
