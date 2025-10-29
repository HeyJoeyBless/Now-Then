import SwiftUI

struct GlassTile: View {
    let width: CGFloat
    let height: CGFloat
    let cornerRadius: CGFloat
    var showShimmer: Bool = false

    @State private var animateShimmer: Bool = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.25), lineWidth: 1)
                )
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(Color.white.opacity(0.08))
                )
                .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)

            if showShimmer {
                shimmerOverlay
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            }
        }
        .frame(width: width, height: height)
        .onAppear {
            if showShimmer { animateShimmer = true }
        }
    }

    private var shimmerOverlay: some View {
        GeometryReader { geo in
            let size = geo.size
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.white.opacity(0.0),
                    Color.white.opacity(0.35),
                    Color.white.opacity(0.0)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(width: size.width * 0.8)
            .rotationEffect(.degrees(20))
            .offset(x: animateShimmer ? size.width : -size.width, y: 0)
            .animation(
                Animation.linear(duration: 1.4)
                    .repeatForever(autoreverses: false),
                value: animateShimmer
            )
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview {
    VStack(spacing: 20) {
        GlassTile(width: 120, height: 120, cornerRadius: 24)
        GlassTile(width: 120, height: 120, cornerRadius: 24, showShimmer: true)
    }
    .padding()
    .background(
        LinearGradient(
            gradient: Gradient(colors: [Color(red: 0.824, green: 0.749, blue: 1.471), .gray]),
            startPoint: .trailing,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    )
}
