import Foundation
#if canImport(RevenueCat)
import RevenueCat
#endif

protocol SubscriptionServiceProtocol: Sendable {
    func checkSubscriptionStatus() async -> SubscriptionStatus
    func purchasePro() async -> Bool
    func restorePurchases() async -> Bool
}

#if canImport(RevenueCat)
final class RevenueCatSubscriptionService: SubscriptionServiceProtocol, @unchecked Sendable {
    func checkSubscriptionStatus() async -> SubscriptionStatus {
        do {
            let customerInfo = try await Purchases.shared.customerInfo()
            let isActive = customerInfo.entitlements[AppConfig.revenueCatProEntitlement]?.isActive == true
            return isActive ? .pro : .free
        } catch {
            AppLogger.subscription.error("Status check failed: \(error.localizedDescription)")
            return .free
        }
    }

    func purchasePro() async -> Bool {
        do {
            let offerings = try await Purchases.shared.offerings()
            guard let package = offerings.current?.availablePackages.first else { return false }
            let result = try await Purchases.shared.purchase(package: package)
            return !result.userCancelled
        } catch {
            AppLogger.subscription.error("Purchase failed: \(error.localizedDescription)")
            return false
        }
    }

    func restorePurchases() async -> Bool {
        do {
            let info = try await Purchases.shared.restorePurchases()
            return info.entitlements[AppConfig.revenueCatProEntitlement]?.isActive == true
        } catch {
            return false
        }
    }
}
#endif

final class MockSubscriptionService: SubscriptionServiceProtocol, @unchecked Sendable {
    var simulatedPro = false

    func checkSubscriptionStatus() async -> SubscriptionStatus {
        simulatedPro ? .pro : .free
    }

    func purchasePro() async -> Bool {
        simulatedPro = true
        return true
    }

    func restorePurchases() async -> Bool {
        simulatedPro
    }
}
