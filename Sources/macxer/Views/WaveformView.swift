import SwiftUI

struct WaveformView: View {
    let waveformData: [Float]
    let currentFrame: Int64
    let totalFrames: Int64

    private var playheadProgress: CGFloat {
        guard totalFrames > 0 else { return 0 }
        return CGFloat(currentFrame) / CGFloat(totalFrames)
    }

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let midY = height / 2

            ZStack {
                // Background
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.black.opacity(0.3))

                // Waveform
                Canvas { context, size in
                    guard !waveformData.isEmpty else { return }

                    let barWidth = size.width / CGFloat(waveformData.count)
                    let maxHeight = size.height / 2

                    for (i, sample) in waveformData.enumerated() {
                        let x = CGFloat(i) * barWidth
                        let barH = CGFloat(sample) * maxHeight
                        let progress = CGFloat(i) / CGFloat(waveformData.count)
                        let color: Color = progress < playheadProgress ? .cyan : .cyan.opacity(0.4)

                        // Upper half
                        context.fill(
                            Path(CGRect(x: x, y: midY - barH, width: max(barWidth - 0.5, 0.5), height: barH)),
                            with: .color(color)
                        )
                        // Lower half (mirror)
                        context.fill(
                            Path(CGRect(x: x, y: midY, width: max(barWidth - 0.5, 0.5), height: barH)),
                            with: .color(color.opacity(0.6))
                        )
                    }
                }

                // Playhead line
                Rectangle()
                    .fill(Color.white)
                    .frame(width: 1.5)
                    .position(x: width * playheadProgress, y: midY)
            }
        }
        .frame(height: 80)
    }
}
