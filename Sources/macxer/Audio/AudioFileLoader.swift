import AVFoundation

struct AudioLoadResult {
    let buffers: [[Float]]  // deinterleaved: one [Float] per channel
    let trackInfo: TrackInfo
}

enum AudioFileLoader {

    static func load(url: URL) throws -> AudioLoadResult {
        let file = try AVAudioFile(forReading: url)

        guard let processingFormat = AVAudioFormat(
            commonFormat: .pcmFormatFloat32,
            sampleRate: file.processingFormat.sampleRate,
            channels: file.processingFormat.channelCount,
            interleaved: false
        ) else {
            throw AudioFileLoaderError.invalidFormat
        }

        let totalFrames = AVAudioFrameCount(file.length)
        guard let pcmBuffer = AVAudioPCMBuffer(pcmFormat: processingFormat, frameCapacity: totalFrames) else {
            throw AudioFileLoaderError.bufferAllocationFailed
        }

        try file.read(into: pcmBuffer)

        let channelCount = Int(processingFormat.channelCount)
        let frameCount = Int(pcmBuffer.frameLength)
        var buffers: [[Float]] = []

        guard let floatChannelData = pcmBuffer.floatChannelData else {
            throw AudioFileLoaderError.noAudioData
        }

        for ch in 0..<channelCount {
            let channelPointer = floatChannelData[ch]
            let channelArray = Array(UnsafeBufferPointer(start: channelPointer, count: frameCount))
            buffers.append(channelArray)
        }

        let sampleRate = file.processingFormat.sampleRate
        let duration = Double(file.length) / sampleRate

        let trackInfo = TrackInfo(
            url: url,
            duration: duration,
            sampleRate: sampleRate,
            totalFrames: file.length,
            channelCount: channelCount
        )

        return AudioLoadResult(buffers: buffers, trackInfo: trackInfo)
    }
}

enum AudioFileLoaderError: Error, LocalizedError {
    case invalidFormat
    case bufferAllocationFailed
    case noAudioData

    var errorDescription: String? {
        switch self {
        case .invalidFormat: return "Failed to create processing format"
        case .bufferAllocationFailed: return "Failed to allocate PCM buffer"
        case .noAudioData: return "No audio data in buffer"
        }
    }
}
