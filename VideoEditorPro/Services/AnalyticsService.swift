import Foundation
import os

@MainActor
@Observable
final class AnalyticsService {
    var editsToday = 0
    var lastEditDate: Date?

    private let storage: StorageService

    init(storage: StorageService) {
        self.storage = storage
        loadEditsToday()
    }

    func loadEditsToday() {
        let today = Date().startOfDay
        lastEditDate = storage.getLastEditDate()

        if let lastEdit = lastEditDate, lastEdit.startOfDay == today {
            editsToday = storage.getEditsCount(for: today)
        } else {
            editsToday = 0
            storage.resetEditsCount()
        }
    }

    func recordVideoEdit() {
        editsToday += 1
        storage.recordEdit(date: .now)
        log(.videoEditCompleted)
    }

    func canEditToday(isPro: Bool) -> Bool {
        isPro || editsToday < AppConfig.freeMaxVideosPerDay
    }

    func freeTierStatus(isPro: Bool) -> FreeTierStatus {
        if isPro { return .upgradeToUnlimited }
        if canEditToday(isPro: false) { return .available }
        return .usedToday
    }

    func log(_ event: AnalyticsEvent) {
        AppLogger.analytics.info("\(event.rawValue)")
    }
}
