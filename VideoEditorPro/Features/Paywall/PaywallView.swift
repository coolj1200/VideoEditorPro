import SwiftUI

struct PaywallView: View {
    @Environment(\.appEnvironment) private var env
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = PaywallViewModel()

    private var subscription: SubscriptionManager {
        env?.subscription ?? SubscriptionManager()
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(spacing: 12) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(ColorPalette.primary)

                    Text(L10n.unlockPro)
                        .font(AppTypography.title1)

                    Text("Get unlimited edits and AI-powered features")
                        .font(AppTypography.body)
                        .foregroundStyle(ColorPalette.textSecondary)
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 12) {
                    PaywallFeatureRow(icon: "infinity", title: "Unlimited edits", description: "No daily limits")
                    PaywallFeatureRow(icon: "wand.and.stars", title: "Advanced AI", description: "Claude + ElevenLabs")
                    PaywallFeatureRow(icon: "text.quote", title: "AI captions", description: "Auto-rewrite subtitles")
                    PaywallFeatureRow(icon: "speaker.wave.3", title: "Text-to-speech", description: "Add voiceovers")
                }
                .padding(.horizontal, 16)

                Spacer()

                VStack(spacing: 12) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("$10")
                            .font(AppTypography.displayLarge)
                        VStack(alignment: .leading) {
                            Text("per month")
                                .font(AppTypography.body)
                                .foregroundStyle(ColorPalette.textSecondary)
                            Text("Cancel anytime")
                                .font(AppTypography.caption)
                                .foregroundStyle(ColorPalette.textTertiary)
                        }
                        Spacer()
                    }

                    Button {
                        Task {
                            if await viewModel.purchase(subscription: subscription) {
                                dismiss()
                            }
                        }
                    } label: {
                        Text(viewModel.isPurchasing ? L10n.processing : L10n.startTrial)
                            .font(AppTypography.headline)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundStyle(.white)
                            .background(ColorPalette.primary)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .disabled(viewModel.isPurchasing)

                    Button("Restore Purchases") {
                        Task {
                            if await viewModel.restore(subscription: subscription) {
                                dismiss()
                            }
                        }
                    }
                    .font(AppTypography.caption)
                    .foregroundStyle(ColorPalette.textSecondary)

                    Button(L10n.continueFree) { dismiss() }
                        .font(AppTypography.body)
                        .foregroundStyle(ColorPalette.primary)
                }
                .padding(.horizontal, 16)
            }
            .padding(.vertical, 32)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

struct PaywallFeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(ColorPalette.primary)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppTypography.headline)
                Text(description)
                    .font(AppTypography.caption)
                    .foregroundStyle(ColorPalette.textSecondary)
            }
            Spacer()
        }
        .padding(12)
        .background(ColorPalette.bgSecondary)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
