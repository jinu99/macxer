import AVFoundation

final class EffectsProcessor {

    let delayNode: AVAudioUnitDelay

    init() {
        delayNode = AVAudioUnitDelay()
        delayNode.delayTime = 0.3
        delayNode.feedback = 40
        delayNode.wetDryMix = 0
        delayNode.lowPassCutoff = 15000
    }

    func update(from state: EffectsState) {
        delayNode.delayTime = TimeInterval(state.delayTime)
        delayNode.feedback = state.delayFeedback
        delayNode.wetDryMix = state.delayEnabled ? state.delayWetDryMix : 0
    }
}
