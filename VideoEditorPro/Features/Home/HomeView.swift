import SwiftUI

struct HomeView: View {
    @Environment(\.appEnvironment) private var env
    @State private var viewModel = HomeViewModel()
    @State private var editorPath: VideoEditorRoute?

    private var subscription: SubscriptionManager { env?.subscription ?? SubscriptionManager() }
    private var analytics: AnalyticsService { env?.analytics ?? AnalyticsService(storage: StorageService()) }

    private var canEdit: Bool {
        viewModel.canEdit(isPro: subscription.isPro, analytics: analytics)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    heroSection
                    ctaSection
                    if !subscription.isPro {
                        freeTierBanner
                    }
                    featuresSection
                }
                .padding(.vertical, 16)
            }
            .background(ColorPalette.bgPrimary.ignoresSafeArea())
            .navigationDestination(item: $editorPath) { route in
                VideoEditorView(videoURL: route.url)
            }
            .sheet(isPresented: $viewModel.showVideoImport) {
                VideoImportView(onVideoSelected: { url in
                    viewModel.showVideoImport = false
                    editorPath = VideoEditorRoute(url: url)
                })
            }
            .sheet(isPresented: $viewModel.showPaywall) {
                PaywallView()
            }
        }
    }

    private var heroSection: some View {
        VStack(spacing: 16) {
            RoundedRectangle(cornerRadius: 16)
                .fill(ColorPalette.primary.opacity(0.1))
                .frame(width: 80, height: 80)
                .overlay {
                    Image(systemName: "video.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(ColorPalette.primary)
                }

            Text("AI Video Editor")
                .font(AppTypography.displayLarge)
                .foregroundStyle(ColorPalette.textPrimary)

            Text(L10n.homeSubtitle)
                .font(AppTypography.body)
                .foregroundStyle(ColorPalette.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 16)
    }

    private var ctaSection: some View {
        VStack(spacing: 12) {
            Button {
                if canEdit {
                    viewModel.showVideoImport = true
                } else {
                    viewModel.showPaywall = true
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.up.circle.fill")
                    Text(L10n.uploadVideo)
                        .font(AppTypography.headline)
                }
                .frame(maxWidth: .infinity, minHeight: 56)
                .foregroundStyle(.white)
                .background(canEdit ? ColorPalette.primary : ColorPalette.secondary)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            if !canEdit && !subscription.isPro {
                Button(L10n.upgradeUnlimited) {
                    viewModel.showPaywall = true
                }
                .font(AppTypography.caption)
                .foregroundStyle(ColorPalette.primary)
            }
        }
        .padding(.horizontal, 16)
    }

    private var freeTierBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "info.circle.fill")
                .foregroundStyle(ColorPalette.warning)
            VStack(alignment: .leading, spacing: 2) {
                Text(L10n.freeTierInfo)
                    .font(AppTypography.caption)
                    .foregroundStyle(ColorPalette.textPrimary)
                Text(L10n.freeTierLimits)
                    .font(AppTypography.caption)
                    .foregroundStyle(ColorPalette.textSecondary)
            }
            Spacer()
        }
        .padding(12)
        .background(ColorPalette.bgSecondary)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 16)
    }

    private var featuresSection: some View {
        VStack(spacing: 12) {
            FeatureCard(
                icon: "wand.and.stars",
                title: "AI Magic Edit",
                subtitle: "Auto-cut, transitions, and perfect pacing in seconds"
            )
            FeatureCard(
                icon: "text.quote",
                title: "Auto Captions",
                subtitle: "Generate accurate subtitles with custom styling"
            )
            FeatureCard(
                icon: "aspectratio",
                title: "Platform Optimized",
                subtitle: "Export for TikTok, YouTube Shorts, and Instagram Reels"
            )
        }
        .padding(.horizontal, 16)
    }
}

struct FeatureCard: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Circle()
                .fill(ColorPalette.primary.opacity(0.1))
                .frame(width: 40, height: 40)
                .overlay {
                    Image(systemName: icon)
                        .foregroundStyle(ColorPalette.primary)
                }
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(AppTypography.headline)
                    .foregroundStyle(ColorPalette.textPrimary)
                Text(subtitle)
                    .font(AppTypography.caption)
                    .foregroundStyle(ColorPalette.textSecondary)
            }
            Spacer()
        }
        .padding(16)
        .background(ColorPalette.bgSecondary)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct VideoEditorRoute: Hashable {
    let url: URL
}
