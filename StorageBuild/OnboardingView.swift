import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var settings: AppSettings
    @State private var page = 0
    private let total = 3

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $page) {
                OnboardPage1(onNext: { withAnimation { page = 1 } }).tag(0)
                OnboardPage2(onNext: { withAnimation { page = 2 } }).tag(1)
                OnboardPage3(onFinish: finish).tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            // Dots + Skip/Next
            VStack(spacing: 20) {
                HStack(spacing: 8) {
                    ForEach(0..<total, id: \.self) { i in
                        Capsule()
                            .fill(i == page ? Color.sbPrimary : Color.sbDivider2)
                            .frame(width: i == page ? 24 : 8, height: 8)
                            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: page)
                    }
                }
                HStack {
                    Button("Skip") { finish() }
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.sbTextSecondary)
                    Spacer()
                    Button(page < total - 1 ? "Next" : "Get Started") {
                        if page < total - 1 { withAnimation { page += 1 } } else { finish() }
                    }
                    .buttonStyle(SBPrimaryButton())
                    .frame(width: 140)
                }
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 44)
        }
        .background(Color.sbBg.ignoresSafeArea())
    }

    private func finish() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            settings.hasCompletedOnboarding = true
        }
    }
}

// MARK: - Page 1: Chaos visualization (tap to trigger burst)
struct OnboardPage1: View {
    var onNext: () -> Void
    @State private var isAnimating = false
    @State private var burst       = false
    @State private var particles   = [ParticleData]()

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                // Gradient background scene
                RoundedRectangle(cornerRadius: 32)
                    .fill(LinearGradient(colors: [Color(hex: "FEF3C7"), Color(hex: "FED7AA")],
                                        startPoint: .topLeading, endPoint: .bottomTrailing))
                    .padding(.horizontal, 24)
                    .frame(height: 320)

                // Scattered boxes (chaotic)
                let boxItems: [(String, CGFloat, CGFloat, Double)] = [
                    ("archivebox.fill", -80, -60, -15),
                    ("cube.box.fill",    60, -80,  20),
                    ("tray.fill",       -40,  30, -10),
                    ("shippingbox.fill", 80,  40,  25),
                    ("doc.text.fill",   -90,  80,  -5),
                    ("questionmark.square.fill", 30, 80, 15),
                ]
                ForEach(Array(boxItems.enumerated()), id: \.offset) { idx, item in
                    Image(systemName: item.0)
                        .font(.system(size: burst ? 20 : 26))
                        .foregroundColor(Color.sbOrange.opacity(0.8))
                        .offset(x: burst ? item.1 * 1.6 : item.1,
                                y: burst ? item.2 * 1.6 : item.2)
                        .rotationEffect(.degrees(burst ? item.3 * 2 : item.3))
                        .opacity(burst ? 0 : 1)
                        .animation(.spring(response: 0.5, dampingFraction: 0.55).delay(Double(idx) * 0.05), value: burst)
                }

                // Tap hint
                VStack(spacing: 8) {
                    Image(systemName: burst ? "checkmark.circle.fill" : "hand.tap.fill")
                        .font(.system(size: 36))
                        .foregroundColor(burst ? Color.sbSuccess : Color.sbOrange)
                        .scaleEffect(burst ? 1.3 : 1.0)
                        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: burst)
                    Text(burst ? "Chaos cleared!" : "Tap to see the chaos")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.sbTextSecondary)
                }
                .offset(y: 10)
            }
            .onTapGesture {
                withAnimation { burst.toggle() }
            }
            .frame(height: 320)

            VStack(alignment: .leading, spacing: 12) {
                Text("Understand the problem")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.sbTextPrimary)
                Text("Items block your renovation.\nBoxes are unlabeled. Things get lost.\nNobody knows where anything is.")
                    .font(.system(size: 16))
                    .foregroundColor(.sbTextSecondary)
                    .lineSpacing(4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 28)
            .padding(.top, 32)

            Spacer()
        }
        .padding(.top, 60)
        .onDisappear { burst = false }
    }
}

// MARK: - Page 2: Drag boxes into zones
struct OnboardPage2: View {
    var onNext: () -> Void
    @State private var boxOffset = CGSize.zero
    @State private var inZone    = false
    @State private var dragStart = false

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                RoundedRectangle(cornerRadius: 32)
                    .fill(LinearGradient(colors: [Color(hex: "EFF6FF"), Color(hex: "DBEAFE")],
                                        startPoint: .topLeading, endPoint: .bottomTrailing))
                    .padding(.horizontal, 24)
                    .frame(height: 320)

                // Drop zone
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(inZone ? Color.sbSuccess : Color.sbPrimary.opacity(0.5),
                                  style: StrokeStyle(lineWidth: 2, dash: [8]))
                    .frame(width: 140, height: 80)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(inZone ? Color.sbSuccess.opacity(0.1) : Color.sbPrimary.opacity(0.06))
                    )
                    .overlay(
                        Text(inZone ? "✓ Organized!" : "Storage Zone A")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(inZone ? .sbSuccess : .sbPrimary)
                    )
                    .offset(y: 40)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: inZone)

                // Draggable box
                VStack(spacing: 4) {
                    Image(systemName: "archivebox.fill")
                        .font(.system(size: 32))
                        .foregroundColor(inZone ? .sbSuccess : .sbOrange)
                    Text("Living Room Box")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.sbTextSecondary)
                }
                .padding(12)
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(dragStart ? 0.18 : 0.08), radius: dragStart ? 12 : 6)
                .scaleEffect(dragStart ? 1.08 : 1)
                .offset(boxOffset.width != 0 || boxOffset.height != 0 ? boxOffset : CGSize(width: -80, height: -70))
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: dragStart)
                .gesture(
                    DragGesture()
                        .onChanged { v in
                            dragStart = true
                            boxOffset = CGSize(width: v.translation.width - 80,
                                              height: v.translation.height - 70)
                            let inDropZone = abs(boxOffset.width) < 70 && abs(boxOffset.height - 110) < 50
                            withAnimation(.spring(response: 0.2, dampingFraction: 0.8)) { inZone = inDropZone }
                        }
                        .onEnded { _ in
                            dragStart = false
                            if inZone {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                    boxOffset = CGSize(width: 0, height: 110)
                                }
                            } else {
                                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                                    boxOffset = CGSize(width: -80, height: -70)
                                    inZone = false
                                }
                            }
                        }
                )

                if !dragStart && boxOffset == .zero {
                    Text("Drag box to zone")
                        .font(.system(size: 11))
                        .foregroundColor(.sbTextInactive)
                        .offset(y: -110)
                }
            }
            .frame(height: 320)

            VStack(alignment: .leading, spacing: 12) {
                Text("Track everything")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.sbTextPrimary)
                Text("Add zones, create boxes, assign items.\nKeep important details in one place\nso nothing gets lost during renovation.")
                    .font(.system(size: 16))
                    .foregroundColor(.sbTextSecondary)
                    .lineSpacing(4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 28)
            .padding(.top, 32)

            Spacer()
        }
        .padding(.top, 60)
        .onDisappear { boxOffset = .zero; inZone = false }
    }
}

// MARK: - Page 3: Scroll-driven progress bars
struct OnboardPage3: View {
    var onFinish: () -> Void
    @State private var scrollProgress: CGFloat = 0
    @State private var appeared = false

    let categories = [("Living Room",  0.85, "22C55E"),
                      ("Bedroom",      0.60, "3B82F6"),
                      ("Kitchen",      0.40, "F97316"),
                      ("Storage Room", 0.20, "A855F7")]

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                RoundedRectangle(cornerRadius: 32)
                    .fill(LinearGradient(colors: [Color(hex: "F0FDF4"), Color(hex: "DCFCE7")],
                                        startPoint: .topLeading, endPoint: .bottomTrailing))
                    .padding(.horizontal, 24)
                    .frame(height: 320)

                VStack(spacing: 14) {
                    ForEach(Array(categories.enumerated()), id: \.offset) { idx, cat in
                        HStack(spacing: 12) {
                            Text(cat.0)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.sbTextPrimary)
                                .frame(width: 110, alignment: .leading)
                            GeometryReader { g in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.sbDivider).frame(height: 10)
                                    Capsule()
                                        .fill(Color(hex: cat.2))
                                        .frame(width: g.size.width * (appeared ? CGFloat(cat.1) : 0), height: 10)
                                        .animation(.spring(response: 0.7, dampingFraction: 0.7)
                                            .delay(0.2 + Double(idx) * 0.15), value: appeared)
                                }
                            }
                            .frame(height: 10)
                            Text("\(Int(cat.1 * 100))%")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(Color(hex: cat.2))
                                .frame(width: 36, alignment: .trailing)
                        }
                    }

                    HStack(spacing: 16) {
                        HStack(spacing: 6) {
                            Circle().fill(Color.sbSuccess).frame(width: 8, height: 8)
                            Text("12 tasks done").font(.system(size: 11)).foregroundColor(.sbTextSecondary)
                        }
                        HStack(spacing: 6) {
                            Circle().fill(Color.sbWarning).frame(width: 8, height: 8)
                            Text("3 pending").font(.system(size: 11)).foregroundColor(.sbTextSecondary)
                        }
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 40)
            }
            .frame(height: 320)
            .onAppear {
                withAnimation { appeared = true }
            }
            .onDisappear { appeared = false }

            VStack(alignment: .leading, spacing: 12) {
                Text("Get better results")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.sbTextPrimary)
                Text("Use clear checks, reports and reminders.\nSee exactly where every item is\nand stay on schedule.")
                    .font(.system(size: 16))
                    .foregroundColor(.sbTextSecondary)
                    .lineSpacing(4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 28)
            .padding(.top, 32)

            Spacer()
        }
        .padding(.top, 60)
    }
}

// MARK: - Helper
struct ParticleData: Identifiable {
    let id = UUID()
    var x: CGFloat; var y: CGFloat; var opacity: Double
}
