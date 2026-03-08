import AppKit
import Combine

final class TrackpadInputManager: ObservableObject {
    @Published var isFingerDown = false
    @Published var currentVelocity: Double = 0
    @Published var cumulativeDelta: Double = 0  // for visual feedback position

    let mapper = ScratchMapper()

    var onScratchRate: ((Double) -> Void)?

    private var eventMonitor: Any?

    func startMonitoring() {
        eventMonitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
            self?.handleScrollEvent(event)
            return event
        }
    }

    func stopMonitoring() {
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
    }

    private func handleScrollEvent(_ event: NSEvent) {
        switch event.phase {
        case .began:
            isFingerDown = true
            let output = mapper.fingerDown()
            currentVelocity = output.velocity
            cumulativeDelta = 0
            onScratchRate?(output.rate)

        case .changed:
            let dy = Double(event.scrollingDeltaY)
            let output = mapper.fingerDrag(deltaY: dy)
            currentVelocity = output.velocity
            cumulativeDelta += dy
            onScratchRate?(output.rate)

        case .ended, .cancelled:
            isFingerDown = false
            currentVelocity = 0
            mapper.fingerUp()

        default:
            break
        }
    }

    deinit {
        stopMonitoring()
    }
}
