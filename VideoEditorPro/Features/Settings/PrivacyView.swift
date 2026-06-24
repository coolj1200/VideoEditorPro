import SwiftUI

struct PrivacyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Privacy Policy")
                    .font(AppTypography.title1)

                Text("VideoSnip processes videos on your device. Speech recognition and basic editing run locally. Pro AI features send caption text to Claude only when you opt in.")
                    .font(AppTypography.body)
                    .foregroundStyle(ColorPalette.textSecondary)

                Text("We do not sell your data. Subscription status is managed by RevenueCat.")
                    .font(AppTypography.body)
                    .foregroundStyle(ColorPalette.textSecondary)
            }
            .padding(16)
        }
        .navigationTitle("Privacy")
        .navigationBarTitleDisplayMode(.inline)
    }
}
