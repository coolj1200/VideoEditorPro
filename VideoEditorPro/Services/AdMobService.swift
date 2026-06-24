import SwiftUI
import UIKit
#if canImport(GoogleMobileAds)
import GoogleMobileAds
#endif

/// Shows an interstitial-style ad during export for free users.
/// Add Google Mobile Ads SPM: https://github.com/googleads/swift-package-manager-google-mobile-ads
@MainActor
@Observable
final class AdMobService {
    static let shared = AdMobService()

    var isShowingAd = false
    var adReady = false

    #if canImport(GoogleMobileAds)
    private var interstitial: GADInterstitialAd?
    #endif

    func configure() {
        #if canImport(GoogleMobileAds)
        GADMobileAds.sharedInstance().start(completionHandler: nil)
        Task { await preloadInterstitial() }
        #else
        adReady = true
        #endif
    }

    func preloadInterstitial() async {
        #if canImport(GoogleMobileAds)
        do {
            interstitial = try await GADInterstitialAd.load(
                withAdUnitID: AppConfig.admobExportInterstitialUnitID,
                request: GADRequest()
            )
            interstitial?.fullScreenContentDelegate = AdMobDelegate.shared
            adReady = true
        } catch {
            adReady = true
        }
        #else
        adReady = true
        #endif
    }

    /// Presents ad then calls `onComplete` on the main actor (export proceeds after).
    func showExportAd(from viewController: UIViewController?, onComplete: @escaping () -> Void) {
        isShowingAd = true

        #if canImport(GoogleMobileAds)
        if let interstitial, let presenter = viewController ?? Self.topViewController() {
            AdMobDelegate.shared.onDismiss = { [weak self] in
                self?.isShowingAd = false
                onComplete()
                Task { await self?.preloadInterstitial() }
            }
            interstitial.present(fromRootViewController: presenter)
            return
        }
        #endif

        onComplete()
        isShowingAd = false
    }

    static func topViewController() -> UIViewController? {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              var controller = scene.windows.first(where: \.isKeyWindow)?.rootViewController else {
            return nil
        }
        while let presented = controller.presentedViewController {
            controller = presented
        }
        return controller
    }
}

#if canImport(GoogleMobileAds)
@MainActor
final class AdMobDelegate: NSObject, GADFullScreenContentDelegate {
    static let shared = AdMobDelegate()
    var onDismiss: (() -> Void)?

    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        onDismiss?()
        onDismiss = nil
    }

    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        onDismiss?()
        onDismiss = nil
    }
}
#endif

/// Placeholder ad UI when AdMob SDK is not linked or ad isn't loaded.
struct ExportAdOverlayView: View {
    let onFinished: () -> Void
    @State private var secondsRemaining: Int

    init(onFinished: @escaping () -> Void) {
        self.onFinished = onFinished
        _secondsRemaining = State(initialValue: Int(AppConfig.exportAdMinimumDisplaySeconds))
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.92).ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "play.rectangle.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(ColorPalette.primary)

                Text("Sponsored")
                    .font(AppTypography.caption)
                    .foregroundStyle(ColorPalette.textTertiary)

                RoundedRectangle(cornerRadius: 12)
                    .fill(ColorPalette.bgSecondary)
                    .frame(height: 200)
                    .overlay {
                        VStack(spacing: 8) {
                            Text("Ad space")
                                .font(AppTypography.title1)
                            Text("Upgrade to Pro for ad-free exports")
                                .font(AppTypography.caption)
                                .foregroundStyle(ColorPalette.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding()
                    }
                    .padding(.horizontal, 32)

                ProgressView("Converting your video…")
                    .tint(.white)

                Text("Ad closes in \(secondsRemaining)s")
                    .font(AppTypography.caption)
                    .foregroundStyle(ColorPalette.textTertiary)
            }
            .padding()
        }
        .onAppear { startAdFlow() }
    }

    private func startAdFlow() {
        #if canImport(GoogleMobileAds)
        AdMobService.shared.showExportAd(from: AdMobService.topViewController()) {
            onFinished()
        }
        #else
        startPlaceholderCountdown()
        #endif
    }

    private func startPlaceholderCountdown() {
        Task {
            while secondsRemaining > 0 {
                try? await Task.sleep(for: .seconds(1))
                secondsRemaining -= 1
            }
            onFinished()
        }
    }
}
