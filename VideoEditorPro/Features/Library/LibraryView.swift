import SwiftUI

struct LibraryView: View {
    @Environment(\.appEnvironment) private var env
    @State private var viewModel = LibraryViewModel()
    @State private var editorRoute: VideoEditorRoute?

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.videos.isEmpty {
                    ContentUnavailableView(
                        "No Videos Yet",
                        systemImage: "film.stack",
                        description: Text("Your edited videos will appear here.")
                    )
                } else {
                    ScrollView {
                        VideoGrid(
                            videos: viewModel.videos,
                            onSelect: { video in
                                editorRoute = VideoEditorRoute(url: video.localURL)
                            },
                            onDelete: { video in
                                if let storage = env?.storage {
                                    viewModel.delete(video, storage: storage)
                                }
                            }
                        )
                        .padding(16)
                    }
                }
            }
            .background(ColorPalette.bgPrimary.ignoresSafeArea())
            .navigationTitle("Library")
            .navigationDestination(item: $editorRoute) { route in
                VideoEditorView(videoURL: route.url)
            }
            .onAppear { reload() }
            .onReceive(NotificationCenter.default.publisher(for: .videoSnipDidExport)) { output in
                if let metadata = output.object as? VideoMetadata, let storage = env?.storage {
                    storage.saveVideoMetadata(metadata)
                }
                reload()
            }
        }
    }

    private func reload() {
        if let storage = env?.storage {
            viewModel.load(from: storage)
        }
    }
}
