import SwiftUI

struct ExportView: View {
    @Environment(\.appEnvironment) private var env
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ExportViewModel
    @State private var didStartFlow = false

    init(videoURL: URL, settings: EditSettings) {
        _viewModel = State(initialValue: ExportViewModel(videoURL: videoURL, settings: settings))
    }

    private var subscription: SubscriptionManager {
        env?.subscription ?? SubscriptionManager()
    }

    var body: some View {
        NavigationStack {
            ZStack {
                mainContent

                if viewModel.showAdOverlay {
                    ExportAdOverlayView {
                        viewModel.adFinished()
                    }
                    .transition(.opacity)
                }
            }
            .navigationTitle("Export")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .disabled(viewModel.isExporting)
                }
            }
            .onAppear {
                guard !didStartFlow else { return }
                didStartFlow = true
                if subscription.isPro {
                    Task { await viewModel.runExport(isPro: true) }
                } else {
                    viewModel.beginExportFlow(isPro: false)
                }
            }
        }
    }

    @ViewBuilder
    private var mainContent: some View {
        VStack(spacing: 24) {
            Spacer()

            statusIcon

            Text(statusTitle)
                .font(AppTypography.title1)

            Text(statusMessage)
                .font(AppTypography.body)
                .foregroundStyle(ColorPalette.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            if viewModel.isExporting {
                ProgressView(value: viewModel.exportProgress)
                    .padding(.horizontal, 32)
                Text("Converting to \(viewModel.settings.dimension.aspectLabel)…")
                    .font(AppTypography.caption)
                    .foregroundStyle(ColorPalette.textTertiary)
            }

            if viewModel.exportPhase == .completed, let url = viewModel.exportedURL {
                Button("Share Video") {
                    presentShare(url)
                }
                .buttonStyle(.bordered)
            }

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(AppTypography.caption)
                    .foregroundStyle(ColorPalette.error)
                    .padding(.horizontal)
            }

            Spacer()

            if viewModel.exportPhase == .completed || viewModel.exportPhase == .failed {
                Button("Done") { dismiss() }
                    .buttonStyle(.borderedProminent)
                    .tint(ColorPalette.primary)
                    .padding(.bottom, 8)
            }
        }
        .padding()
    }

    private var statusIcon: some View {
        Group {
            switch viewModel.exportPhase {
            case .completed:
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(ColorPalette.success)
            case .converting, .showingAd:
                Image(systemName: "arrow.triangle.2.circlepath")
                    .foregroundStyle(ColorPalette.primary)
                    .rotationEffect(.degrees(viewModel.isExporting ? 360 : 0))
                    .animation(viewModel.isExporting ? .linear(duration: 1).repeatForever(autoreverses: false) : .default, value: viewModel.isExporting)
            default:
                Image(systemName: "square.and.arrow.up")
                    .foregroundStyle(ColorPalette.primary)
            }
        }
        .font(.system(size: 64))
    }

    private var statusTitle: String {
        switch viewModel.exportPhase {
        case .idle, .showingAd: "Preparing export"
        case .converting: "Exporting video"
        case .completed: "Exported!"
        case .failed: "Export failed"
        }
    }

    private var statusMessage: String {
        switch viewModel.exportPhase {
        case .idle, .showingAd:
            subscription.isPro
                ? "Starting conversion…"
                : "Free exports include a short ad while we convert your video."
        case .converting:
            "Resizing to \(viewModel.settings.dimension.rawValue) with audio preserved."
        case .completed:
            "Saved to Photos in \(viewModel.settings.dimension.aspectLabel) format."
        case .failed:
            viewModel.errorMessage ?? "Something went wrong."
        }
    }

    private func presentShare(_ url: URL) {
        guard let presenter = AdMobService.topViewController() else { return }
        let controller = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        presenter.present(controller, animated: true)
    }
}
