import SwiftUI

struct MagicEditSection: View {
    @Bindable var viewModel: VideoEditorViewModel

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "wand.and.stars")
                    .foregroundStyle(ColorPalette.primary)
                Text("Length")
                    .font(AppTypography.headline)
            }

            Text("Choose a target length, or keep the full video and only change dimensions on export.")
                .font(AppTypography.caption)
                .foregroundStyle(ColorPalette.textSecondary)

            if viewModel.isAnalyzing {
                HStack(spacing: 8) {
                    ProgressView()
                    Text("Processing video...")
                        .font(AppTypography.body)
                        .foregroundStyle(ColorPalette.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(ColorPalette.bgSecondary)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(MagicEditLength.allCases, id: \.self) { length in
                        Button {
                            viewModel.applyMagicEdit(length: length)
                        } label: {
                            VStack(spacing: 4) {
                                Text(length.label)
                                    .font(AppTypography.headline)
                                Text(length.subtitle)
                                    .font(AppTypography.caption)
                                    .opacity(0.9)
                            }
                            .frame(maxWidth: .infinity, minHeight: 52)
                            .foregroundStyle(
                                viewModel.selectedLength == length ? .white : ColorPalette.textPrimary
                            )
                            .background(
                                viewModel.selectedLength == length
                                ? ColorPalette.primary
                                : ColorPalette.bgSecondary
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if let duration = viewModel.magicEditPreviewDuration {
                Text("Output length: \(formatDuration(duration))")
                    .font(AppTypography.caption)
                    .foregroundStyle(ColorPalette.textSecondary)
            }
        }
    }

    private func formatDuration(_ seconds: Double) -> String {
        let total = Int(seconds.rounded())
        let m = total / 60
        let s = total % 60
        return m > 0 ? "\(m)m \(s)s" : "\(s)s"
    }
}
