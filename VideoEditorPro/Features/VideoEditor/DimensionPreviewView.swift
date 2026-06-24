import AVFoundation
import SwiftUI

/// Shows how the video will appear when cropped to the target aspect ratio (e.g. 9:16).
struct DimensionPreviewView: View {
    let url: URL
    let dimension: VideoDimension

    private var targetAspect: CGFloat {
        dimension.renderSize.width / dimension.renderSize.height
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Preview")
                    .font(AppTypography.headline)
                    .foregroundStyle(ColorPalette.textPrimary)
                Spacer()
                Text(dimension.rawValue)
                    .font(AppTypography.caption)
                    .foregroundStyle(ColorPalette.textSecondary)
            }

            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.black)

                AspectFillVideoPlayer(url: url)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)

                VStack {
                    Spacer()
                    Text("Cropped to \(dimension.aspectLabel)")
                        .font(AppTypography.caption)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.black.opacity(0.55))
                        .clipShape(Capsule())
                        .padding(.bottom, 10)
                }
            }
            .aspectRatio(targetAspect, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .frame(maxHeight: 320)

            Text("This is how your video will look when exported. Sides may be cropped to fit \(dimension.aspectLabel).")
                .font(AppTypography.caption)
                .foregroundStyle(ColorPalette.textSecondary)
        }
    }
}

struct AspectFillVideoPlayer: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> PlayerContainerView {
        let view = PlayerContainerView()
        view.configure(url: url)
        return view
    }

    func updateUIView(_ uiView: PlayerContainerView, context: Context) {
        if uiView.currentURL != url {
            uiView.configure(url: url)
        }
    }

    static func dismantleUIView(_ uiView: PlayerContainerView, coordinator: ()) {
        uiView.teardown()
    }
}

final class PlayerContainerView: UIView {
    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private(set) var currentURL: URL?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .black
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer?.frame = bounds
    }

    func configure(url: URL) {
        teardown()
        currentURL = url
        let item = AVPlayerItem(url: url)
        let player = AVPlayer(playerItem: item)
        player.isMuted = false
        player.actionAtItemEnd = .none

        let layer = AVPlayerLayer(player: player)
        layer.videoGravity = .resizeAspectFill
        self.layer.addSublayer(layer)

        self.player = player
        self.playerLayer = layer
        player.play()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(loopVideo),
            name: .AVPlayerItemDidPlayToEndTime,
            object: item
        )
    }

    func teardown() {
        NotificationCenter.default.removeObserver(self)
        player?.pause()
        playerLayer?.removeFromSuperlayer()
        player = nil
        playerLayer = nil
        currentURL = nil
    }

    @objc private func loopVideo(_ notification: Notification) {
        player?.seek(to: .zero)
        player?.play()
    }
}
