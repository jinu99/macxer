import Foundation
import os

final class ScratchEngine: @unchecked Sendable {

    // MARK: - Audio data (set once from main thread before rendering)

    private var buffers: [[Float]] = []
    private var sampleRate: Double = 44100
    private var totalFrames: Int64 = 0

    // MARK: - Atomic playhead & rate

    private let _playhead = OSAllocatedUnfairLock(initialState: 0.0)
    private let _targetRate = OSAllocatedUnfairLock(initialState: 1.0)

    var playhead: Double {
        get { _playhead.withLock { $0 } }
        set { _playhead.withLock { $0 = newValue } }
    }

    var targetRate: Double {
        get { _targetRate.withLock { $0 } }
        set { _targetRate.withLock { $0 = newValue } }
    }

    // MARK: - Rate smoothing

    private var currentRate: Double = 1.0
    private let smoothingAlpha: Double = 0.3

    // MARK: - Public API

    func loadAudio(buffers: [[Float]], sampleRate: Double, totalFrames: Int64) {
        self.buffers = buffers
        self.sampleRate = sampleRate
        self.totalFrames = totalFrames
        self.playhead = 0
        self.targetRate = 1.0
        self.currentRate = 1.0
    }

    func renderSamples(into buffer: UnsafeMutablePointer<Float>, frameCount: Int, channelCount: Int) {
        let chCount = min(channelCount, buffers.count)
        guard chCount > 0, totalFrames > 0 else {
            // silence
            buffer.initialize(repeating: 0, count: frameCount * channelCount)
            return
        }

        let target = targetRate
        var head = playhead
        let total = Double(totalFrames)

        for frame in 0..<frameCount {
            // EMA rate smoothing
            currentRate += smoothingAlpha * (target - currentRate)

            for ch in 0..<channelCount {
                let srcCh = ch < chCount ? ch : 0
                let sample = hermiteInterpolate(channel: srcCh, position: head)
                buffer[frame * channelCount + ch] = sample
            }

            head += currentRate

            // clamp to valid range
            if head < 0 { head = 0 }
            if head >= total { head = total - 1 }
        }

        playhead = head
    }

    // MARK: - Hermite 4-point interpolation

    private func hermiteInterpolate(channel: Int, position: Double) -> Float {
        let buf = buffers[channel]
        let len = buf.count

        guard len > 0 else { return 0 }

        let intPos = Int(position)
        let frac = Float(position - Double(intPos))

        func safeSample(_ idx: Int) -> Float {
            if idx < 0 { return buf[0] }
            if idx >= len { return buf[len - 1] }
            return buf[idx]
        }

        let y0 = safeSample(intPos - 1)
        let y1 = safeSample(intPos)
        let y2 = safeSample(intPos + 1)
        let y3 = safeSample(intPos + 2)

        let c0 = y1
        let c1 = 0.5 * (y2 - y0)
        let c2 = y0 - 2.5 * y1 + 2.0 * y2 - 0.5 * y3
        let c3 = 0.5 * (y3 - y0) + 1.5 * (y1 - y2)

        return c0 + frac * (c1 + frac * (c2 + frac * c3))
    }
}
