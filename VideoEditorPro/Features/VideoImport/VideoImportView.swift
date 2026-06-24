import PhotosUI
import SwiftUI

struct VideoImportView: View {
    @Environment(\.appEnvironment) private var env
    @Environment(\.dismiss) private var dismiss

    var onVideoSelected: ((URL) -> Void)?

    @State private var viewModel = VideoImportViewModel()
    @State private var editorRoute: VideoEditorRoute?

    private var analytics: AnalyticsService {
        env?.analytics ?? AnalyticsService(storage: StorageService())
    }

    private var subscription: SubscriptionManager {
        env?.subscription ?? SubscriptionManager()
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                Image(systemName: "film.stack")
                    .font(.system(size: 56))
                    .foregroundStyle(ColorPalette.primary)

                Text("Import Video")
                    .font(AppTypography.title1)

                Text("Choose from Photos or Files")
                    .font(AppTypography.body)
                    .foregroundStyle(ColorPalette.textSecondary)

                PhotosPicker(
                    selection: $viewModel.selectedItem,
                    matching: .videos
                ) {
                    Label("Photo Library", systemImage: "photo.on.rectangle")
                        .font(AppTypography.headline)
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(.borderedProminent)
                .tint(ColorPalette.primary)
                .padding(.horizontal, 24)

                Button {
                    viewModel.showDocumentPicker = true
                } label: {
                    Label("Browse Files", systemImage: "folder")
                        .font(AppTypography.headline)
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(.bordered)
                .padding(.horizontal, 24)

                if viewModel.pickerManager.isLoading {
                    ProgressView("Importing...")
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Create")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .onChange(of: viewModel.selectedItem) { _, _ in
                Task { await handlePhotoPick() }
            }
            .sheet(isPresented: $viewModel.showDocumentPicker) {
                DocumentPickerView { url in
                    viewModel.showDocumentPicker = false
                    Task { await handleDocument(url) }
                }
            }
            .navigationDestination(item: $editorRoute) { route in
                VideoEditorView(videoURL: route.url)
            }
        }
    }

    private func handlePhotoPick() async {
        guard let url = await viewModel.pickerManager.loadVideoURL(from: viewModel.selectedItem) else { return }
        openEditor(with: url)
    }

    private func handleDocument(_ url: URL) async {
        do {
            let stored = try await viewModel.importFromDocument(url: url)
            openEditor(with: stored)
        } catch {
            viewModel.pickerManager.errorMessage = error.localizedDescription
        }
    }

    private func openEditor(with url: URL) {
        guard analytics.canEditToday(isPro: subscription.isPro) else { return }
        analytics.recordVideoEdit()
        if let onVideoSelected {
            onVideoSelected(url)
            dismiss()
        } else {
            editorRoute = VideoEditorRoute(url: url)
        }
    }
}
