import SwiftUI

struct TurntableView: View {
    let currentFrame: Int64
    let totalFrames: Int64
    let isPlaying: Bool
    let isTouching: Bool
    let fingerVelocity: Double
    let cumulativeDelta: Double

    private var rotation: Double {
        guard totalFrames > 0 else { return 0 }
        return Double(currentFrame) / Double(totalFrames) * 360 * 20
    }

    var body: some View {
        ZStack {
            // Platter base
            Circle()
                .fill(Color(white: 0.08))
                .frame(width: 260, height: 260)

            // Vinyl record
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(white: 0.15), .black, Color(white: 0.05)],
                            center: .center,
                            startRadius: 20,
                            endRadius: 115
                        )
                    )
                    .frame(width: 240, height: 240)

                ForEach(0..<12, id: \.self) { i in
                    Circle()
                        .stroke(Color.white.opacity(0.04), lineWidth: 0.5)
                        .frame(width: CGFloat(45 + i * 15), height: CGFloat(45 + i * 15))
                }

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.red.opacity(0.9), .red.opacity(0.6)],
                            center: .center,
                            startRadius: 2,
                            endRadius: 30
                        )
                    )
                    .frame(width: 55, height: 55)

                Circle()
                    .fill(Color(white: 0.3))
                    .frame(width: 8, height: 8)

                RoundedRectangle(cornerRadius: 1)
                    .fill(Color.white.opacity(0.5))
                    .frame(width: 2, height: 20)
                    .offset(y: -42)
            }
            .rotationEffect(.degrees(rotation))

            // Touch feedback strip — right edge of LP
            TouchFeedbackStrip(
                isPlaying: isPlaying,
                isTouching: isTouching,
                velocity: fingerVelocity,
                cumulativeDelta: cumulativeDelta
            )
        }
    }
}

// Overlaid on the right side of the LP — renders finger activity
struct TouchFeedbackStrip: View {
    let isPlaying: Bool
    let isTouching: Bool
    let velocity: Double
    let cumulativeDelta: Double

    var body: some View {
        ZStack {
            // Semi-transparent strip on right edge
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.black.opacity(isTouching ? 0.5 : 0.2))
                .frame(width: 28, height: 180)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(stripBorder, lineWidth: 1.5)
                )

            if isPlaying {
                // Finger position dot — moves with cumulative scroll
                let normalizedY = (cumulativeDelta / 200).clamped(to: -1...1)

                Circle()
                    .fill(isTouching ? Color.orange : Color.orange.opacity(0.3))
                    .frame(width: isTouching ? 14 : 8, height: isTouching ? 14 : 8)
                    .offset(y: normalizedY * 70)
                    .shadow(color: isTouching ? .orange.opacity(0.6) : .clear, radius: 6)
                    .animation(.interactiveSpring(duration: 0.08), value: normalizedY)

                // Velocity trail lines
                if isTouching && abs(velocity) > 0.05 {
                    ForEach(0..<3, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 1)
                            .fill(Color.orange.opacity(0.3 - Double(i) * 0.1))
                            .frame(width: 12, height: 2)
                            .offset(y: normalizedY * 70 + (velocity > 0 ? 1 : -1) * Double(i + 1) * 6)
                    }
                }
            }
        }
        .offset(x: 100) // position on right edge of 240px LP
    }

    private var stripBorder: Color {
        if !isPlaying { return .clear }
        if isTouching { return .orange.opacity(0.7) }
        return .orange.opacity(0.15)
    }
}

extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
