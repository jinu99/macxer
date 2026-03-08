import AVFoundation

final class EQProcessor {

    let eqNode: AVAudioUnitEQ

    init() {
        eqNode = AVAudioUnitEQ(numberOfBands: 3)

        let low = eqNode.bands[0]
        low.filterType = .parametric
        low.frequency = 80
        low.bandwidth = 1.0
        low.gain = 0
        low.bypass = false

        let mid = eqNode.bands[1]
        mid.filterType = .parametric
        mid.frequency = 1000
        mid.bandwidth = 1.0
        mid.gain = 0
        mid.bypass = false

        let high = eqNode.bands[2]
        high.filterType = .parametric
        high.frequency = 10000
        high.bandwidth = 1.0
        high.gain = 0
        high.bypass = false
    }

    func update(from state: EQState) {
        let low = eqNode.bands[0]
        low.frequency = state.lowFreq
        low.gain = state.lowGain

        let mid = eqNode.bands[1]
        mid.frequency = state.midFreq
        mid.gain = state.midGain

        let high = eqNode.bands[2]
        high.frequency = state.highFreq
        high.gain = state.highGain
    }
}
