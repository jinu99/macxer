import SwiftUI
import AppKit

// NSSlider vertical — SwiftUI Slider rotationEffect는 히트 영역이 깨짐
struct VerticalSlider: NSViewRepresentable {
    @Binding var value: Float
    let range: ClosedRange<Float>
    var onChange: () -> Void = {}

    func makeNSView(context: Context) -> NSSlider {
        let slider = NSSlider(value: Double(value),
                              minValue: Double(range.lowerBound),
                              maxValue: Double(range.upperBound),
                              target: context.coordinator,
                              action: #selector(Coordinator.valueChanged(_:)))
        slider.isVertical = true
        slider.numberOfTickMarks = 5
        slider.allowsTickMarkValuesOnly = false
        return slider
    }

    func updateNSView(_ nsView: NSSlider, context: Context) {
        nsView.doubleValue = Double(value)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject {
        var parent: VerticalSlider
        init(_ parent: VerticalSlider) { self.parent = parent }

        @objc func valueChanged(_ sender: NSSlider) {
            parent.value = Float(sender.doubleValue)
            parent.onChange()
        }
    }
}

struct EQView: View {
    @Binding var eq: EQState
    var onChanged: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            Text("EQ")
                .font(.headline)
                .foregroundColor(.secondary)

            HStack(spacing: 12) {
                eqSlider(label: "Lo", value: $eq.lowGain)
                eqSlider(label: "Mid", value: $eq.midGain)
                eqSlider(label: "Hi", value: $eq.highGain)
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 8).fill(Color.black.opacity(0.2)))
    }

    private func eqSlider(label: String, value: Binding<Float>) -> some View {
        VStack(spacing: 4) {
            Text(String(format: "%+.0f", value.wrappedValue))
                .font(.system(.caption, design: .monospaced))
                .foregroundColor(.cyan)

            VerticalSlider(value: value, range: -12...12, onChange: onChanged)
                .frame(width: 24, height: 120)

            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}
