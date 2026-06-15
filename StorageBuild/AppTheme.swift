import SwiftUI

// MARK: - Color Palette
extension Color {
    static let sbBg        = Color(hex: "F8FAFC")
    static let sbBg2       = Color(hex: "EEF2F7")
    static let sbBg3       = Color(hex: "E5EAF2")
    static let sbCard      = Color(hex: "FFFFFF")
    static let sbCard2     = Color(hex: "F1F5F9")
    static let sbDivider   = Color(hex: "E2E8F0")
    static let sbDivider2  = Color(hex: "CBD5E1")
    static let sbPrimary       = Color(hex: "3B82F6")
    static let sbPrimaryActive = Color(hex: "2563EB")
    static let sbPrimaryLight  = Color(hex: "60A5FA")
    static let sbOrange        = Color(hex: "F97316")
    static let sbOrangeLight   = Color(hex: "FB923C")
    static let sbOrangePale    = Color(hex: "FDBA74")
    static let sbSuccess   = Color(hex: "22C55E")
    static let sbWarning   = Color(hex: "FACC15")
    static let sbError     = Color(hex: "EF4444")
    static let sbBlue      = Color(hex: "3B82F6")
    static let sbTextPrimary   = Color(hex: "0F172A")
    static let sbTextSecondary = Color(hex: "475569")
    static let sbTextInactive  = Color(hex: "94A3B8")

    init(hex: String) {
        let h = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: h).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch h.count {
        case 3:  (a,r,g,b) = (255,(int>>8)*17,(int>>4 & 0xF)*17,(int & 0xF)*17)
        case 6:  (a,r,g,b) = (255,int>>16,int>>8 & 0xFF,int & 0xFF)
        case 8:  (a,r,g,b) = (int>>24,int>>16 & 0xFF,int>>8 & 0xFF,int & 0xFF)
        default: (a,r,g,b) = (255,0,0,0)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255, opacity: Double(a)/255)
    }
}

// MARK: - Button Styles
struct SBPrimaryButton: ButtonStyle {
    var color: Color = .sbPrimary
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(configuration.isPressed ? color.opacity(0.85) : color)
            .cornerRadius(12)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct SBSecondaryButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(Color.sbTextPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(configuration.isPressed ? Color.sbBg3 : Color.sbDivider)
            .cornerRadius(12)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct SBSmallButton: ButtonStyle {
    var color: Color = .sbPrimary
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(color)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(color.opacity(0.12))
            .cornerRadius(8)
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Card Modifier
struct SBCardModifier: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color.sbCard)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

extension View {
    func sbCard(_ padding: CGFloat = 16) -> some View { modifier(SBCardModifier(padding: padding)) }
}

// MARK: - Text Field
struct SBTextField: View {
    var placeholder: String
    @Binding var text: String
    var icon: String? = nil
    var isMultiline = false

    var body: some View {
        HStack(alignment: isMultiline ? .top : .center, spacing: 10) {
            if let icon = icon {
                Image(systemName: icon)
                    .foregroundColor(.sbTextInactive)
                    .frame(width: 20)
                    .padding(.top, isMultiline ? 2 : 0)
            }
            if isMultiline {
                ZStack(alignment: .topLeading) {
                    if text.isEmpty {
                        Text(placeholder)
                            .foregroundColor(.sbTextInactive)
                            .font(.system(size: 16))
                    }
                    TextEditor(text: $text)
                        .font(.system(size: 16))
                        .foregroundColor(.sbTextPrimary)
                        .frame(minHeight: 80)
                        .background(Color.clear)
                }
            } else {
                TextField(placeholder, text: $text)
                    .font(.system(size: 16))
                    .foregroundColor(.sbTextPrimary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color.sbCard2)
        .cornerRadius(10)
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.sbDivider, lineWidth: 1))
    }
}

// MARK: - Status Badge
struct SBBadge: View {
    var text: String
    var color: Color
    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(color)
            .padding(.horizontal, 8).padding(.vertical, 3)
            .background(color.opacity(0.12))
            .cornerRadius(6)
    }
}

// MARK: - Section Header
struct SBSectionHeader: View {
    var title: String
    var action: String? = nil
    var onAction: (() -> Void)? = nil
    var body: some View {
        HStack {
            Text(title.uppercased())
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.sbTextInactive)
                .tracking(0.6)
            Spacer()
            if let a = action, let fn = onAction {
                Button(a, action: fn)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.sbPrimary)
            }
        }
    }
}

// MARK: - Empty State
struct SBEmptyState: View {
    var icon: String
    var title: String
    var subtitle: String
    var buttonTitle: String? = nil
    var onButton: (() -> Void)? = nil
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 52)).foregroundColor(.sbTextInactive)
            Text(title).font(.system(size: 18, weight: .semibold)).foregroundColor(.sbTextPrimary)
            Text(subtitle).font(.system(size: 14)).foregroundColor(.sbTextSecondary).multilineTextAlignment(.center)
            if let t = buttonTitle, let fn = onButton {
                Button(t, action: fn).buttonStyle(SBPrimaryButton()).frame(maxWidth: 200).padding(.top, 8)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Mini Stat Card
struct SBStatCard: View {
    var title: String
    var value: String
    var icon: String
    var color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon).font(.system(size: 16)).foregroundColor(color)
                Spacer()
            }
            Text(value).font(.system(size: 24, weight: .bold)).foregroundColor(.sbTextPrimary)
            Text(title).font(.system(size: 12)).foregroundColor(.sbTextSecondary)
        }
        .sbCard()
    }
}

// MARK: - Progress Bar
struct SBProgressBar: View {
    var progress: Double
    var color: Color = .sbPrimary
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.sbBg3).frame(height: 6)
                Capsule().fill(color).frame(width: geo.size.width * CGFloat(min(max(progress, 0), 1)), height: 6)
            }
        }
        .frame(height: 6)
    }
}

// MARK: - Navigation Bar Modifier
struct SBNavBarModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .navigationBarTitleDisplayMode(.large)
    }
}
