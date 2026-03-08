import SwiftUI

struct EffectsView: View {
    @Binding var effects: EffectsState
    var onChanged: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Delay")
                    .font(.headline)
                    .foregroundColor(.secondary)
                Spacer()
                Toggle("", isOn: $effects.delayEnabled)
                    .toggleStyle(.switch)
                    .labelsHidden()
                    .onChange(of: effects.delayEnabled) { _, _ in onChanged() }
            }

            Group {
                labeledSlider("Time", value: $effects.delayTime, range: 0.01...1.0,
                              format: "%.2fs")
                labeledSlider("Feedback", value: $effects.delayFeedback, range: 0...90,
                              format: "%.0f%%")
                labeledSlider("Mix", value: $effects.delayWetDryMix, range: 0...100,
                              format: "%.0f%%")
            }
            .disabled(!effects.delayEnabled)
            .opacity(effects.delayEnabled ? 1.0 : 0.4)
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 8).fill(Color.black.opacity(0.2)))
    }

    private func labeledSlider(_ label: String, value: Binding<Float>,
                                range: ClosedRange<Float>, format: String) -> some View {
        HStack {
            Text(label)
                .font(.caption)
                .frame(width: 60, alignment: .leading)
            Slider(value: value, in: range)
                .onChange(of: value.wrappedValue) { _, _ in onChanged() }
            Text(String(format: format, value.wrappedValue))
                .font(.system(.caption, design: .monospaced))
                .frame(width: 50, alignment: .trailing)
        }
    }
}
