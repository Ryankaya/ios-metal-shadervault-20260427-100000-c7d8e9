import SwiftUI

struct ShaderCardView: View {
    let shader: ShaderModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Preview thumbnail
            ZStack {
                LinearGradient(
                    colors: [
                        shader.type.accentColor.opacity(0.45),
                        shader.type.accentColor.opacity(0.12)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: shader.type.icon)
                    .font(.system(size: 44, weight: .thin))
                    .foregroundStyle(shader.type.accentColor)
                    .shadow(color: shader.type.accentColor.opacity(0.6), radius: 12)
            }
            .frame(height: 110)
            .clipShape(UnevenRoundedRectangle(
                topLeadingRadius: 14, bottomLeadingRadius: 0,
                bottomTrailingRadius: 0, topTrailingRadius: 14
            ))

            VStack(alignment: .leading, spacing: 4) {
                Text(shader.type.displayName)
                    .font(.subheadline.bold())
                    .foregroundStyle(.primary)
                Text(shader.type.tagline)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
        }
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: .black.opacity(0.07), radius: 8, x: 0, y: 3)
    }
}
