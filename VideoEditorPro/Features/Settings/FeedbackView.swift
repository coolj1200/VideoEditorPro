import SwiftUI

struct FeedbackView: View {
    @State private var message = ""
    @State private var sent = false

    var body: some View {
        VStack(spacing: 16) {
            TextEditor(text: $message)
                .frame(minHeight: 160)
                .padding(8)
                .background(ColorPalette.bgSecondary)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            Button("Send Feedback") {
                sent = true
            }
            .buttonStyle(.borderedProminent)
            .tint(ColorPalette.primary)
            .disabled(message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

            if sent {
                Text("Thanks for your feedback!")
                    .font(AppTypography.caption)
                    .foregroundStyle(ColorPalette.success)
            }

            Spacer()
        }
        .padding(16)
        .navigationTitle("Feedback")
        .navigationBarTitleDisplayMode(.inline)
    }
}
