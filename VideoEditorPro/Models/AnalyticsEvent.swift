import Foundation

enum AnalyticsEvent: String, Sendable {
    case videoImportStarted
    case videoEditCompleted
    case exportCompleted
    case paywallViewed
    case subscriptionPurchased
    case freeTierLimitReached
}
