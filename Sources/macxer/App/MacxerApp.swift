import SwiftUI
import AppKit

@main
struct MacxerApp: App {

    init() {
        // SPM executable needs explicit activation to show windows
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowStyle(.titleBar)
        .defaultSize(width: 800, height: 560)
    }
}
