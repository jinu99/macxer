import Accelerate

enum WaveformAnalyzer {

    static func generateWaveform(from samples: [Float], targetCount: Int) -> [Float] {
        guard !samples.isEmpty, targetCount > 0 else { return [] }

        let sampleCount = samples.count

        if sampleCount <= targetCount {
            return samples
        }

        let samplesPerBin = sampleCount / targetCount
        var result = [Float](repeating: 0, count: targetCount)

        samples.withUnsafeBufferPointer { srcPtr in
            guard let base = srcPtr.baseAddress else { return }

            for i in 0..<targetCount {
                let offset = i * samplesPerBin
                let count = min(samplesPerBin, sampleCount - offset)
                guard count > 0 else { continue }

                // Absolute values into temp buffer for peak detection
                var absValues = [Float](repeating: 0, count: count)
                vDSP_vabs(base + offset, 1, &absValues, 1, vDSP_Length(count))

                var peak: Float = 0
                vDSP_maxv(absValues, 1, &peak, vDSP_Length(count))
                result[i] = peak
            }
        }

        return result
    }
}
