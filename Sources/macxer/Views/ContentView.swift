import SwiftUI

struct ContentView: View {
    @StateObject private var appState = AppState()

    var body: some View {
        HStack(spacing: 0) {
            // Left: Turntable (touch strip is part of turntable now)
            TurntableView(
                currentFrame: appState.playbackState.currentFrame,
                totalFrames: appState.trackInfo?.totalFrames ?? 0,
                isPlaying: appState.playbackState.mode == .playing,
                isTouching: appState.playbackState.isTouching,
                fingerVelocity: appState.trackpadInput.currentVelocity,
                cumulativeDelta: appState.trackpadInput.cumulativeDelta
            )
            .frame(width: 310)
            .padding()

            Divider()

            // Right: Controls
            VStack(spacing: 16) {
                TransportView(
                    mode: appState.playbackState.mode,
                    trackTitle: appState.trackInfo?.title,
                    onOpen: { appState.loadFile() },
                    onPlayStop: { appState.togglePlay() },
                    onStop: { appState.stopPlayback() }
                )

                WaveformView(
                    waveformData: appState.waveformData,
                    currentFrame: appState.playbackState.currentFrame,
                    totalFrames: appState.trackInfo?.totalFrames ?? 0
                )

                HStack(alignment: .top, spacing: 16) {
                    EQView(eq: $appState.playbackState.eq) {
                        appState.updateEQ()
                    }

                    EffectsView(effects: $appState.playbackState.effects) {
                        appState.updateEffects()
                    }
                }

                // Keyboard shortcuts hint
                HStack(spacing: 12) {
                    shortcutHint("Space", "Play")
                    shortcutHint("O", "Open")
                    shortcutHint("1/2/3", "EQ Kill")
                    shortcutHint("D", "Delay")
                }
                .padding(.top, 4)

                if let error = appState.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                }

                Spacer()
            }
            .padding()
        }
        .frame(minWidth: 750, minHeight: 520)
        .background(Color(nsColor: .windowBackgroundColor))
        .onAppear {
            appState.trackpadInput.startMonitoring()
        }
        .onDisappear {
            appState.trackpadInput.stopMonitoring()
        }
        // Keyboard handling
        .background(KeyboardHandler(appState: appState))
    }

    private func shortcutHint(_ key: String, _ action: String) -> some View {
        HStack(spacing: 3) {
            Text(key)
                .font(.system(.caption2, design: .monospaced))
                .padding(.horizontal, 4)
                .padding(.vertical, 2)
                .background(RoundedRectangle(cornerRadius: 3).fill(Color.white.opacity(0.1)))
            Text(action)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

// NSViewRepresentable to capture keyDown events window-wide
struct KeyboardHandler: NSViewRepresentable {
    let appState: AppState

    func makeNSView(context: Context) -> KeyCaptureView {
        let view = KeyCaptureView()
        view.appState = appState
        DispatchQueue.main.async {
            view.window?.makeFirstResponder(view)
        }
        return view
    }

    func updateNSView(_ nsView: KeyCaptureView, context: Context) {}

    final class KeyCaptureView: NSView {
        weak var appState: AppState?

        override var acceptsFirstResponder: Bool { true }

        override func keyDown(with event: NSEvent) {
            guard let appState else {
                super.keyDown(with: event)
                return
            }

            let key = event.charactersIgnoringModifiers ?? ""
            let cmd = event.modifierFlags.contains(.command)

            Task { @MainActor in
                switch key {
                case " ":
                    appState.togglePlay()

                case "o" where cmd:
                    appState.loadFile()

                case "1":
                    appState.toggleEQKill(band: 0)
                case "2":
                    appState.toggleEQKill(band: 1)
                case "3":
                    appState.toggleEQKill(band: 2)

                case "d":
                    appState.playbackState.effects.delayEnabled.toggle()
                    appState.updateEffects()

                case "\u{1B}": // Escape
                    appState.stopPlayback()

                default:
                    break
                }
            }
        }
    }
}
