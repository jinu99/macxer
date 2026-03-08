import SwiftUI
import Combine

@MainActor
final class AppState: ObservableObject {

    @Published var playbackState = PlaybackState()
    @Published var scratchState = ScratchState()
    @Published var trackInfo: TrackInfo?
    @Published var waveformData: [Float] = []
    @Published var errorMessage: String?

    let audioEngine = AudioEngine()
    let trackpadInput = TrackpadInputManager()

    private var playheadTimer: Timer?

    init() {
        // Trackpad → audio engine (always active when playing)
        trackpadInput.onScratchRate = { [weak self] rate in
            guard let self else { return }
            Task { @MainActor in
                guard self.playbackState.mode == .playing else { return }
                self.audioEngine.scratchEngine.targetRate = rate
                self.playbackState.isTouching = self.trackpadInput.isFingerDown
            }
        }

        // Spinback timer also updates rate
        trackpadInput.mapper.onRateChanged = { [weak self] rate in
            guard let self else { return }
            Task { @MainActor in
                guard self.playbackState.mode == .playing else { return }
                self.audioEngine.scratchEngine.targetRate = rate
                self.playbackState.isTouching = false
            }
        }
    }

    // MARK: - File loading

    func loadFile() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.audio]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false

        guard panel.runModal() == .OK, let url = panel.url else { return }
        loadFile(url: url)
    }

    func loadFile(url: URL) {
        do {
            try audioEngine.loadFile(url: url)

            let result = try AudioFileLoader.load(url: url)
            trackInfo = result.trackInfo

            let samples = result.buffers.first ?? []
            waveformData = WaveformAnalyzer.generateWaveform(from: samples, targetCount: 800)

            playbackState.isFileLoaded = true
            playbackState.mode = .stopped
            playbackState.currentFrame = 0
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Transport

    func togglePlay() {
        guard playbackState.isFileLoaded else { return }

        switch playbackState.mode {
        case .stopped:
            audioEngine.scratchEngine.targetRate = 1.0
            do {
                try audioEngine.start()
                playbackState.mode = .playing
                startPlayheadTimer()
            } catch {
                errorMessage = error.localizedDescription
            }

        case .playing:
            audioEngine.scratchEngine.targetRate = 0
            audioEngine.stop()
            playbackState.mode = .stopped
            playbackState.isTouching = false
            stopPlayheadTimer()
        }
    }

    func stopPlayback() {
        audioEngine.scratchEngine.targetRate = 0
        audioEngine.stop()
        playbackState.mode = .stopped
        playbackState.isTouching = false
        stopPlayheadTimer()
    }

    // MARK: - EQ & Effects

    func updateEQ() {
        audioEngine.updateEQ(playbackState.eq)
    }

    func updateEffects() {
        audioEngine.updateEffects(playbackState.effects)
    }

    // EQ kill: toggle band to -12dB (kill) or 0dB (restore)
    func toggleEQKill(band: Int) {
        switch band {
        case 0:
            playbackState.eq.lowGain = playbackState.eq.lowGain <= -12 ? 0 : -12
        case 1:
            playbackState.eq.midGain = playbackState.eq.midGain <= -12 ? 0 : -12
        case 2:
            playbackState.eq.highGain = playbackState.eq.highGain <= -12 ? 0 : -12
        default: break
        }
        updateEQ()
    }

    // MARK: - Playhead tracking

    private func startPlayheadTimer() {
        playheadTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.playbackState.currentFrame = Int64(self.audioEngine.scratchEngine.playhead)
            }
        }
    }

    private func stopPlayheadTimer() {
        playheadTimer?.invalidate()
        playheadTimer = nil
    }
}
