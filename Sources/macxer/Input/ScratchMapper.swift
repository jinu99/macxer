import Foundation

final class ScratchMapper {
    var sensitivity: Double = 0.15
    var spinbackDuration: Double = 0.4

    private var spinbackTimer: Timer?
    private var spinbackStartRate: Double = 0.0
    private var spinbackStartTime: TimeInterval = 0

    // Current output rate (updated by spinback timer)
    private(set) var currentRate: Double = 0.0

    var onRateChanged: ((Double) -> Void)?

    struct MappedOutput {
        let rate: Double
        let phase: ScratchPhase
        let velocity: Double
    }

    // Finger just touched — like hand on spinning vinyl → immediate stop
    func fingerDown() -> MappedOutput {
        cancelSpinback()
        currentRate = 0
        return MappedOutput(rate: 0, phase: .scratching, velocity: 0)
    }

    // Finger dragging — scratch movement
    func fingerDrag(deltaY: Double) -> MappedOutput {
        cancelSpinback()
        let velocity = -deltaY * sensitivity
        currentRate = velocity
        return MappedOutput(rate: currentRate, phase: .scratching, velocity: max(-1, min(1, velocity)))
    }

    // Finger lifted — release vinyl, spinback to normal play speed
    func fingerUp() {
        spinbackStartRate = currentRate
        spinbackStartTime = ProcessInfo.processInfo.systemUptime

        cancelSpinback()
        spinbackTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            self?.tickSpinback()
        }
    }

    private func tickSpinback() {
        let elapsed = ProcessInfo.processInfo.systemUptime - spinbackStartTime
        let t = min(elapsed / spinbackDuration, 1.0)

        // Ease-out: fast initial acceleration, smooth arrival at 1.0
        let eased = 1.0 - pow(1.0 - t, 3.0)

        currentRate = spinbackStartRate + (1.0 - spinbackStartRate) * eased
        onRateChanged?(currentRate)

        if t >= 1.0 {
            currentRate = 1.0
            onRateChanged?(1.0)
            cancelSpinback()
        }
    }

    func cancelSpinback() {
        spinbackTimer?.invalidate()
        spinbackTimer = nil
    }
}
