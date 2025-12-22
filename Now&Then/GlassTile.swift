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
            let diagonal = sqrt(size.width * size.width + size.height * size.height)
            
            LinearGradient(
                gradient: Gradient(stops: [
                    .init(color: Color.white.opacity(0.0), location: 0.0),
                    .init(color: Color.white.opacity(0.0), location: 0.3),
                    .init(color: Color.white.opacity(0.4), location: 0.5),
                    .init(color: Color.white.opacity(0.0), location: 0.7),
                    .init(color: Color.white.opacity(0.0), location: 1.0)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(width: diagonal * 0.6)
            .rotationEffect(.degrees(-45))
            .offset(
                x: animateShimmer ? diagonal : -diagonal,
                y: animateShimmer ? diagonal : -diagonal
            )
            .blur(radius: 20)
            .animation(
                Animation.linear(duration: 2.0)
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
            gradient: Gradient(colors: [
                Color(red: 0.310, green: 0.749, blue: 0.0),  // #4FBF00 - vibrant green
                Color(red: 0.2, green: 0.6, blue: 0.1)      // Darker green shade
            ]),
            startPoint: .trailing,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    )
}
