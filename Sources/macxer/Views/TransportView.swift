import SwiftUI

struct TransportView: View {
    let mode: PlaybackMode
    let trackTitle: String?
    var onOpen: () -> Void
    var onPlayStop: () -> Void
    var onStop: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Text(trackTitle ?? "No track loaded")
                .font(.system(.body, design: .monospaced))
                .foregroundColor(trackTitle != nil ? .white : .secondary)
                .lineLimit(1)
                .truncationMode(.middle)

            HStack(spacing: 16) {
                Button(action: onOpen) {
                    Image(systemName: "folder.fill")
                        .font(.title2)
                }
                .buttonStyle(.plain)
                .foregroundColor(.secondary)

                Button(action: onPlayStop) {
                    Image(systemName: mode == .playing ? "pause.fill" : "play.fill")
                        .font(.title)
                }
                .buttonStyle(.plain)
                .foregroundColor(mode == .playing ? .cyan : .white)
                .disabled(trackTitle == nil)

                Button(action: onStop) {
                    Image(systemName: "stop.fill")
                        .font(.title2)
                }
                .buttonStyle(.plain)
                .foregroundColor(.secondary)
                .disabled(mode == .stopped)
            }
        }
    }
}
