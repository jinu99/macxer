import Foundation

enum ScratchPhase {
    case idle
    case scratching
    case releasing
}

struct ScratchState {
    var phase: ScratchPhase = .idle
    var velocity: Double = 0.0        // normalized -1.0 ... 1.0 (negative = reverse)
    var pressure: Double = 0.0        // 0.0 ... 1.0 (Force Touch)
    var rawDeltaY: Double = 0.0       // raw pixel delta from trackpad
    var playheadPosition: Double = 0  // in frames
    var rate: Double = 1.0            // playback rate (negative = reverse)
    var timestamp: TimeInterval = 0
}
