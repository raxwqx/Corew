import SwiftUI
import UIKit

enum Theme {
    static let background = Color(hex: 0x050506)
    static let surface = Color(hex: 0x111114)
    static let surfaceElevated = Color(hex: 0x1A1A1F)
    static let silver = Color(hex: 0xC9CDD4)
    static let silverBright = Color(hex: 0xF2F4F7)
    static let silverDim = Color(hex: 0x7A7F88)
    static let stroke = Color.white.opacity(0.08)
    static let danger = Color(hex: 0xFF5A5A)
    static let corner: CGFloat = 18

    static let metallic = LinearGradient(
        colors: [
            Color(hex: 0xFFFFFF),
            Color(hex: 0xB9BEC7),
            Color(hex: 0xE8EBF0),
            Color(hex: 0x8F959E),
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let placeholder = LinearGradient(
        colors: [Color(hex: 0x2A2A31), Color(hex: 0x101013)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let surfaceGradient = LinearGradient(
        colors: [Color.white.opacity(0.06), Color.white.opacity(0.015)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

struct MetallicBackground: View {
    var body: some View {
        ZStack {
            Theme.background
            LinearGradient(
                colors: [
                    Color.white.opacity(0.07),
                    Color.clear,
                    Color.white.opacity(0.03),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            RadialGradient(
                colors: [Color.white.opacity(0.10), Color.clear],
                center: .topTrailing,
                startRadius: 10,
                endRadius: 520
            )
            RadialGradient(
                colors: [Color.white.opacity(0.05), Color.clear],
                center: .bottomLeading,
                startRadius: 10,
                endRadius: 460
            )
            LinearGradient(
                colors: [Color.clear, Color.black.opacity(0.55)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
    }
}

struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(configuration.isPressed ? 0.82 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct SectionTitle: View {
    let title: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(.white)
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Theme.silverDim)
            }
        }
    }
}

enum Motion {
    static let page = Animation.easeInOut(duration: 0.24)
    static let panel = Animation.easeInOut(duration: 0.2)
    static let spring = Animation.interactiveSpring(
        response: 0.42,
        dampingFraction: 0.86,
        blendDuration: 0.2
    )
}

enum TimeFormat {
    static func clock(_ seconds: Double) -> String {
        guard seconds.isFinite, seconds > 0 else { return "0:00" }
        let total = Int(seconds.rounded())
        let minutes = total / 60
        let remaining = total % 60
        if minutes >= 60 {
            return String(format: "%d:%02d:%02d", minutes / 60, minutes % 60, remaining)
        }
        return String(format: "%d:%02d", minutes, remaining)
    }

    static func total(
        _ seconds: Double,
        _ localization: LocalizationManager = .shared
    ) -> String {
        guard seconds.isFinite, seconds > 0 else {
            return localization.f("time.minutes", 0)
        }
        let minutes = Int((seconds / 60).rounded())
        if minutes >= 60 {
            return localization.f("time.hoursMinutes", minutes / 60, minutes % 60)
        }
        return localization.f("time.minutes", minutes)
    }
}

enum Haptics {
    static func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func medium() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
}
