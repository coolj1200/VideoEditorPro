import Foundation

@MainActor
@Observable
final class PaywallViewModel {
    var isPurchasing = false
    var errorMessage: String?

    func purchase(subscription: SubscriptionManager) async -> Bool {
        isPurchasing = true
        defer { isPurchasing = false }
        let success = await subscription.purchasePro()
        if !success {
            errorMessage = "Purchase could not be completed."
        }
        return success
    }

    func restore(subscription: SubscriptionManager) async -> Bool {
        isPurchasing = true
        defer { isPurchasing = false }
        return await subscription.restorePurchases()
    }
}
