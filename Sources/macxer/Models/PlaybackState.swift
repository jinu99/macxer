import Foundation

enum PlaybackMode {
    case stopped
    case playing
}

struct EQState {
    var lowGain: Float = 0    // dB, -12 ... +12
    var midGain: Float = 0
    var highGain: Float = 0

    var lowFreq: Float = 80
    var midFreq: Float = 1000
    var highFreq: Float = 10000
}

struct EffectsState {
    var delayEnabled: Bool = false
    var delayTime: Float = 0.3       // seconds
    var delayFeedback: Float = 40    // percent 0-100
    var delayWetDryMix: Float = 30   // percent 0-100
}

struct PlaybackState {
    var mode: PlaybackMode = .stopped
    var currentFrame: Int64 = 0
    var isFileLoaded: Bool = false
    var isTouching: Bool = false     // finger on trackpad = hand on vinyl
    var eq: EQState = EQState()
    var effects: EffectsState = EffectsState()
}
