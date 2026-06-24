import SwiftUI

enum ColorPalette {
    static let primary = Color(red: 0.04, green: 0.52, blue: 1.0)
    static let secondary = Color(red: 0.6, green: 0.6, blue: 0.6)
    static let success = Color(red: 0.20, green: 0.78, blue: 0.35)
    static let warning = Color(red: 1.0, green: 0.58, blue: 0.0)
    static let error = Color(red: 1.0, green: 0.24, blue: 0.19)

    static let bgPrimary = Color.adaptive(
        light: Color(red: 1, green: 1, blue: 1),
        dark: Color(red: 0.11, green: 0.11, blue: 0.12)
    )
    static let bgSecondary = Color.adaptive(
        light: Color(red: 0.95, green: 0.95, blue: 0.97),
        dark: Color(red: 0.17, green: 0.17, blue: 0.18)
    )
    static let bgTertiary = Color.adaptive(
        light: Color(red: 0.98, green: 0.98, blue: 1.0),
        dark: Color(red: 0.22, green: 0.22, blue: 0.24)
    )

    static let textPrimary = Color.adaptive(light: .black, dark: .white)
    static let textSecondary = Color.adaptive(
        light: Color(red: 0.24, green: 0.24, blue: 0.27),
        dark: Color(red: 0.92, green: 0.92, blue: 0.96)
    )
    static let textTertiary = Color(red: 0.60, green: 0.60, blue: 0.60)

    static let borderTertiary = Color.adaptive(
        light: Color.black.opacity(0.1),
        dark: Color.white.opacity(0.15)
    )
    static let borderSecondary = Color.adaptive(
        light: Color.black.opacity(0.2),
        dark: Color.white.opacity(0.25)
    )
}

enum AppTypography {
    static let displayLarge = Font.system(size: 32, weight: .semibold)
    static let title1 = Font.system(size: 20, weight: .semibold)
    static let headline = Font.system(size: 16, weight: .semibold)
    static let body = Font.system(size: 16, weight: .regular)
    static let caption = Font.system(size: 13, weight: .regular)
    static let mono = Font.system(size: 13, weight: .regular, design: .monospaced)
}

extension Color {
    static func adaptive(light: Color, dark: Color) -> Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}
