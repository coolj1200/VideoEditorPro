import SwiftUI

struct SubtitleEditorView: View {
    @Bindable var viewModel: VideoEditorViewModel
    @Environment(\.appEnvironment) private var env
    @State private var captionError: String?

    private var speechService: SpeechToTextService {
        env?.speechService ?? SpeechToTextService()
    }

    var body: some View {
        VStack(spacing: 16) {
            Button {
                Task { await generateCaptions() }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "waveform")
                    Text(speechService.isTranscribing ? "Transcribing..." : "Auto-generate captions")
                        .font(AppTypography.headline)
                }
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(.white)
                .background(ColorPalette.primary)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .disabled(speechService.isTranscribing)
            .padding(.horizontal, 16)

            if let captionError {
                Text(captionError)
                    .font(AppTypography.caption)
                    .foregroundStyle(ColorPalette.error)
                    .padding(.horizontal, 16)
            }

            List {
                ForEach(viewModel.subtitles) { subtitle in
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(formatSubtitleTime(subtitle.startTime))
                                .font(AppTypography.caption)
                                .foregroundStyle(ColorPalette.textTertiary)
                            Text(subtitle.text)
                                .font(AppTypography.body)
                        }
                        Spacer()
                        Button(role: .destructive) {
                            viewModel.subtitles.removeAll { $0.id == subtitle.id }
                            viewModel.editSettings.subtitles = viewModel.subtitles
                        } label: {
                            Image(systemName: "trash")
                        }
                    }
                }
            }
            .listStyle(.plain)
        }
        .navigationTitle("Subtitles")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func generateCaptions() async {
        captionError = nil
        do {
            let entries = try await speechService.transcribeAudio(from: viewModel.finalVideoURL)
            viewModel.subtitles = SubtitleService.mergeOverlapping(entries)
            viewModel.editSettings.subtitles = viewModel.subtitles
            if viewModel.subtitles.isEmpty {
                captionError = "No speech detected in this video."
            }
        } catch {
            captionError = error.localizedDescription
        }
    }
}
