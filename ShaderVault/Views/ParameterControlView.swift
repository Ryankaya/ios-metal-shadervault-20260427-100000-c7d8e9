import SwiftUI

struct ParameterControlView: View {
    let name: String
    let range: ClosedRange<Double>
    @Binding var value: Float

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(name)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(String(format: "%.3f", value))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.primary)
            }
            Slider(
                value: Binding(
                    get: { Double(value) },
                    set: { value = Float($0) }
                ),
                in: range
            )
            .tint(.white.opacity(0.8))
        }
    }
}
