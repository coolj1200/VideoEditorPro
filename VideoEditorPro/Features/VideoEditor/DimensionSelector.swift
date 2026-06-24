import SwiftUI

struct DimensionSelector: View {
    @Binding var selected: VideoDimension

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Dimensions")
                .font(AppTypography.headline)
                .foregroundStyle(ColorPalette.textPrimary)

            HStack(spacing: 12) {
                ForEach(VideoDimension.allCases, id: \.self) { dimension in
                    Button {
                        selected = dimension
                    } label: {
                        Text(dimension.rawValue)
                            .font(AppTypography.caption)
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .foregroundStyle(selected == dimension ? .white : ColorPalette.textPrimary)
                            .background(selected == dimension ? ColorPalette.primary : ColorPalette.bgSecondary)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
