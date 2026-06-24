import SwiftUI

struct VideoEditorView: View {
    @Environment(\.appEnvironment) private var env
    @State private var viewModel: VideoEditorViewModel
    @State private var showExport = false

    private var subscription: SubscriptionManager {
        env?.subscription ?? SubscriptionManager()
    }

    init(videoURL: URL) {
        _viewModel = State(initialValue: VideoEditorViewModel(videoURL: videoURL))
    }

    var body: some View {
        VStack(spacing: 16) {
            ScrollView {
                VStack(spacing: 20) {
                    DimensionPreviewView(
                        url: viewModel.previewURL,
                        dimension: viewModel.selectedDimension
                    )
                    .padding(.horizontal, 16)

                    DimensionSelector(selected: $viewModel.selectedDimension)
                        .padding(.horizontal, 16)
                        .onChange(of: viewModel.selectedDimension) { _, value in
                            viewModel.editSettings.dimension = value
                        }

                    MagicEditSection(viewModel: viewModel)
                        .padding(.horizontal, 16)

                    subtitlesSection
                        .padding(.horizontal, 16)

                    Button {
                        showExport = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "square.and.arrow.up")
                            Text("Export")
                                .font(AppTypography.headline)
                        }
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(.white)
                        .background(ColorPalette.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                }
                .padding(.top, 8)
            }
        }
        .background(ColorPalette.bgPrimary.ignoresSafeArea())
        .navigationTitle("Edit Video")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showExport) {
            ExportView(
                videoURL: viewModel.finalVideoURL,
                settings: viewModel.editSettings
            )
        }
        .alert("Error", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private var subtitlesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "text.quote")
                Text("Subtitles")
                    .font(AppTypography.headline)
                Spacer()
                if !subscription.isPro {
                    Text("Free")
                        .font(AppTypography.caption)
                        .foregroundStyle(ColorPalette.success)
                }
            }

            NavigationLink {
                SubtitleEditorView(viewModel: viewModel)
            } label: {
                HStack {
                    Text(
                        viewModel.subtitles.isEmpty
                        ? "Add subtitles"
                        : "\(viewModel.subtitles.count) captions"
                    )
                    .font(AppTypography.body)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(ColorPalette.textTertiary)
                }
                .padding(12)
                .background(ColorPalette.bgSecondary)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)
        }
    }
}
