import SwiftUI

struct VideoGrid: View {
    let videos: [VideoMetadata]
    let onSelect: (VideoMetadata) -> Void
    let onDelete: (VideoMetadata) -> Void

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(videos, id: \.id) { video in
                Button {
                    onSelect(video)
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(ColorPalette.bgSecondary)
                            .aspectRatio(9 / 16, contentMode: .fit)
                            .overlay {
                                Image(systemName: "play.circle.fill")
                                    .font(.largeTitle)
                                    .foregroundStyle(ColorPalette.primary)
                            }

                        Text(video.title)
                            .font(AppTypography.caption)
                            .foregroundStyle(ColorPalette.textPrimary)
                            .lineLimit(1)

                        Text(DateFormatter.videoTimestamp.string(from: video.createdDate))
                            .font(AppTypography.caption)
                            .foregroundStyle(ColorPalette.textTertiary)
                    }
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button(role: .destructive) {
                        onDelete(video)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
    }
}
