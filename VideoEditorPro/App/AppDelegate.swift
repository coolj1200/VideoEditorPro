import UIKit
#if canImport(RevenueCat)
import RevenueCat
#endif

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        #if canImport(RevenueCat)
        if !AppConfig.revenueCatAPIKey.hasPrefix("YOUR_") {
            Purchases.logLevel = .debug
            Purchases.configure(withAPIKey: AppConfig.revenueCatAPIKey)
        }
        #endif
        Task { @MainActor in
            AdMobService.shared.configure()
        }
        return true
    }
}
