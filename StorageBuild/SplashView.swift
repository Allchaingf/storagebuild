import SwiftUI

struct SplashView: View {
    @Binding var isVisible: Bool
    @State private var isAnimating   = false
    @State private var bgOpacity     = 0.0
    @State private var gridOpacity   = 0.0
    @State private var boxesOffset   = [CGFloat](repeating: 60, count: 6)
    @State private var boxesOpacity  = [Double](repeating: 0, count: 6)
    @State private var logoScale     = 0.4
    @State private var logoOpacity   = 0.0
    @State private var titleOffset   = CGFloat(30)
    @State private var titleOpacity  = 0.0
    @State private var exitScale     = 1.0
    @State private var exitOpacity   = 1.0
    @State private var floatAnim     = false

    let boxIcons  = ["archivebox.fill", "cube.box.fill", "tray.fill", "shippingbox.fill", "externaldrive.fill", "internaldrive"]
    let boxColors = ["3B82F6", "F97316", "22C55E", "A855F7", "F59E0B", "EC4899"]
    let positions: [(CGFloat, CGFloat)] = [
        (-110, -60), (90, -80), (-60, 0), (110, 20), (-90, 70), (60, 90)
    ]

    var body: some View {
        ZStack {
            // Layer 1: Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color(hex: "1E3A5F"), Color(hex: "2563EB"), Color(hex: "3B82F6")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .opacity(bgOpacity)

            // Animated grid lines
            GridLinesView()
                .opacity(gridOpacity * 0.3)

            // Layer 2: Floating storage boxes
            ForEach(0..<6, id: \.self) { i in
                Image(systemName: boxIcons[i])
                    .font(.system(size: 28))
                    .foregroundColor(Color(hex: boxColors[i]).opacity(0.7))
                    .offset(
                        x: positions[i].0 + (floatAnim ? CGFloat(i % 2 == 0 ? 8 : -8) : 0),
                        y: positions[i].1 + boxesOffset[i] + (floatAnim ? CGFloat(i % 3 == 0 ? 6 : -6) : 0)
                    )
                    .opacity(boxesOpacity[i])
                    .rotationEffect(.degrees(floatAnim ? Double(i * 12 - 30) : 0))
            }

            // Layer 3: Logo + Title
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 100, height: 100)
                    Circle()
                        .fill(Color.white.opacity(0.10))
                        .frame(width: 80, height: 80)
                    Image(systemName: "map.fill")
                        .font(.system(size: 40, weight: .semibold))
                        .foregroundColor(.white)
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)

                VStack(spacing: 6) {
                    Text("StorageBuild")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text("Smart repair assistant")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.75))
                        .tracking(1.2)
                }
                .offset(y: titleOffset)
                .opacity(titleOpacity)
            }
        }
        .scaleEffect(exitScale)
        .opacity(exitOpacity)
        .onAppear { startAnimation() }
        .onDisappear { stopAnimation() }
    }

    private func startAnimation() {
        isAnimating = true

        // Phase 1 (0-0.6s): background
        withAnimation(.easeIn(duration: 0.6)) { bgOpacity = 1 }
        withAnimation(.easeIn(duration: 0.8).delay(0.3)) { gridOpacity = 1 }

        // Phase 2 (0.6-1.4s): boxes fly in
        for i in 0..<6 {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.4 + Double(i) * 0.1)) {
                boxesOffset[i] = 0
                boxesOpacity[i] = 1
            }
        }

        // Floating loop starts at 1.2s
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            guard isAnimating else { return }
            withAnimation(Animation.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                floatAnim = true
            }
        }

        // Phase 3 (1.4-2.2s): logo + title
        withAnimation(.spring(response: 0.5, dampingFraction: 0.65).delay(1.4)) {
            logoScale   = 1.0
            logoOpacity = 1.0
        }
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(1.7)) {
            titleOffset  = 0
            titleOpacity = 1.0
        }

        // Phase 4 (2.5s): exit — logo scales up and screen fades
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.7) {
            guard isAnimating else { return }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                exitScale   = 1.15
                exitOpacity = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isVisible = false
            }
        }
    }

    private func stopAnimation() {
        isAnimating = false
        floatAnim   = false
        bgOpacity   = 0
        gridOpacity = 0
        for i in 0..<6 { boxesOffset[i] = 60; boxesOpacity[i] = 0 }
        logoScale   = 0.4
        logoOpacity = 0
        titleOffset = 30
        titleOpacity = 0
        exitScale   = 1.0
        exitOpacity = 1.0
    }
}

// MARK: - Grid Lines background decoration
struct GridLinesView: View {
    var body: some View {
        GeometryReader { geo in
            let cols = Int(geo.size.width / 40) + 2
            let rows = Int(geo.size.height / 40) + 2
            ZStack {
                ForEach(0..<cols, id: \.self) { c in
                    Rectangle()
                        .fill(Color.white)
                        .frame(width: 0.5)
                        .offset(x: CGFloat(c) * 40 - geo.size.width / 2)
                }
                ForEach(0..<rows, id: \.self) { r in
                    Rectangle()
                        .fill(Color.white)
                        .frame(height: 0.5)
                        .offset(y: CGFloat(r) * 40 - geo.size.height / 2)
                }
            }
        }
        .ignoresSafeArea()
    }
}
