import Foundation
#if canImport(RevenueCat)
import RevenueCat
#endif

@MainActor
@Observable
final class SubscriptionManager {
    var status: SubscriptionStatus = .free
    var isPro = false
    var isLoading = false
    var localizedPrice = "$\(AppConfig.proPrice)/mo"

    private let service: any SubscriptionServiceProtocol

    init(service: (any SubscriptionServiceProtocol)? = nil) {
        #if canImport(RevenueCat)
        self.service = service ?? RevenueCatSubscriptionService()
        #else
        self.service = service ?? MockSubscriptionService()
        #endif
    }

    func configureIfNeeded() {
        #if canImport(RevenueCat)
        guard !AppConfig.revenueCatAPIKey.hasPrefix("YOUR_") else { return }
        Purchases.logLevel = .debug
        Purchases.configure(withAPIKey: AppConfig.revenueCatAPIKey)
        #endif
    }

    func checkSubscriptionStatus() async {
        isLoading = true
        defer { isLoading = false }
        let newStatus = await service.checkSubscriptionStatus()
        status = newStatus
        isPro = newStatus == .pro
    }

    func purchasePro() async -> Bool {
        isLoading = true
        defer { isLoading = false }
        let success = await service.purchasePro()
        if success {
            await checkSubscriptionStatus()
        }
        return success
    }

    func restorePurchases() async -> Bool {
        isLoading = true
        defer { isLoading = false }
        let success = await service.restorePurchases()
        await checkSubscriptionStatus()
        return success
    }

    func hasFeature(_ feature: AppConfig.Feature) -> Bool {
        let enabled = isPro ? AppConfig.proEnabledFeatures : AppConfig.freeEnabledFeatures
        return enabled.contains(feature)
    }
}
