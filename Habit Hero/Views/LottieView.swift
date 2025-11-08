//
//  LottieView.swift
//  Habit Hero App
//
//  Updated: Scales to fill parent using Auto Layout. Fits screen better.
//

import SwiftUI
import Lottie

/// SwiftUI wrapper around Lottie's UIView-based player.
struct LottieView: UIViewRepresentable {
    /// Use either a bundled animation by `name` OR provide a `LottieAnimation`.
    var name: String? = nil
    var animation: LottieAnimation? = nil

    /// Playback configuration
    var loopMode: LottieLoopMode = .playOnce
    var speed: CGFloat = 1.0
    /// Use `.scaleAspectFill` to fill the screen. Change to `.scaleAspectFit` if you prefer full containment.
    var contentMode: UIView.ContentMode = .scaleAspectFill
    var backgroundBehavior: LottieBackgroundBehavior = .pauseAndRestore

    /// Bind to start/stop playback. When playback completes (playOnce), this will be set to false.
    @Binding var isPlaying: Bool

    // MARK: - Container that pins the player to all edges
    final class PlayerContainer: UIView {
        let player = LottieAnimationView()
        override init(frame: CGRect) {
            super.init(frame: frame)
            setup()
        }
        required init?(coder: NSCoder) { super.init(coder: coder); setup() }
        private func setup() {
            translatesAutoresizingMaskIntoConstraints = false
            player.translatesAutoresizingMaskIntoConstraints = false
            addSubview(player)
            NSLayoutConstraint.activate([
                player.leadingAnchor.constraint(equalTo: leadingAnchor),
                player.trailingAnchor.constraint(equalTo: trailingAnchor),
                player.topAnchor.constraint(equalTo: topAnchor),
                player.bottomAnchor.constraint(equalTo: bottomAnchor)
            ])
        }
    }

    // MARK: - UIViewRepresentable
    func makeUIView(context: Context) -> PlayerContainer {
        let container = PlayerContainer()
        let view = container.player
        view.backgroundBehavior = backgroundBehavior
        view.contentMode = contentMode
        view.loopMode = loopMode
        view.animationSpeed = speed
        view.clipsToBounds = true
        if let animation {
            view.animation = animation
        } else if let name {
            view.animation = LottieAnimation.named(name)
        }
        return container
    }

    func updateUIView(_ container: PlayerContainer, context: Context) {
        let view = container.player

        // Ensure animation is set (in case the view is recreated)
        if view.animation == nil {
            if let animation {
                view.animation = animation
            } else if let name {
                view.animation = LottieAnimation.named(name)
            }
        }

        view.loopMode = loopMode
        view.animationSpeed = speed
        view.contentMode = contentMode

        if isPlaying {
            view.play { _ in
                // Auto-reset after a single play
                DispatchQueue.main.async { isPlaying = false }
            }
        } else if view.isAnimationPlaying {
            view.stop()
        }
    }
}
