import AVFoundation

final class AudioEngine {

    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?

    let scratchEngine = ScratchEngine()
    private let eqProcessor = EQProcessor()
    private let effectsProcessor = EffectsProcessor()

    private var channelCount: Int = 2
    private var currentSampleRate: Double = 44100

    // MARK: - Public API

    func loadFile(url: URL) throws {
        stop()

        let result = try AudioFileLoader.load(url: url)
        channelCount = result.trackInfo.channelCount
        currentSampleRate = result.trackInfo.sampleRate

        scratchEngine.loadAudio(
            buffers: result.buffers,
            sampleRate: result.trackInfo.sampleRate,
            totalFrames: result.trackInfo.totalFrames
        )

        setupGraph()
    }

    func start() throws {
        try engine.start()
    }

    func stop() {
        if engine.isRunning {
            engine.stop()
        }
        if sourceNode != nil {
            engine.reset()
            sourceNode = nil
        }
    }

    func updateEQ(_ state: EQState) {
        eqProcessor.update(from: state)
    }

    func updateEffects(_ state: EffectsState) {
        effectsProcessor.update(from: state)
    }

    // MARK: - Graph setup

    private func setupGraph() {
        let renderChannelCount = channelCount
        let scratch = scratchEngine

        guard let format = AVAudioFormat(
            standardFormatWithSampleRate: currentSampleRate,
            channels: AVAudioChannelCount(renderChannelCount)
        ) else { return }

        let node = AVAudioSourceNode(format: format) { _, _, frameCount, audioBufferList -> OSStatus in
            let ablPointer = UnsafeMutableAudioBufferListPointer(audioBufferList)
            let frames = Int(frameCount)

            // Render interleaved into a temp buffer, then deinterleave
            let totalSamples = frames * renderChannelCount
            let interleavedBuffer = UnsafeMutablePointer<Float>.allocate(capacity: totalSamples)
            defer { interleavedBuffer.deallocate() }

            scratch.renderSamples(into: interleavedBuffer, frameCount: frames, channelCount: renderChannelCount)

            // Copy to output audio buffer list (deinterleaved)
            for ch in 0..<min(ablPointer.count, renderChannelCount) {
                guard let channelData = ablPointer[ch].mData?.assumingMemoryBound(to: Float.self) else { continue }
                for frame in 0..<frames {
                    channelData[frame] = interleavedBuffer[frame * renderChannelCount + ch]
                }
            }

            return noErr
        }

        sourceNode = node

        engine.attach(node)
        engine.attach(eqProcessor.eqNode)
        engine.attach(effectsProcessor.delayNode)

        engine.connect(node, to: eqProcessor.eqNode, format: format)
        engine.connect(eqProcessor.eqNode, to: effectsProcessor.delayNode, format: format)
        engine.connect(effectsProcessor.delayNode, to: engine.mainMixerNode, format: format)
    }
}
