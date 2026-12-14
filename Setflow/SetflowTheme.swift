import SwiftUI

// MARK: - LOGGEDIN DESIGN SYSTEM
// Official visual identity: Forest Green + Lime
// Adaptive light and dark mode support.


// MARK: 1. Dynamic Color Support

extension Color {
    init(light: Color, dark: Color) {
        self.init(
            UIColor { traits in
                traits.userInterfaceStyle == .dark
                ? UIColor(dark)
                : UIColor(light)
            }
        )
    }
}


// MARK: 2. Brand Colors

enum LoggedInColors {

    // Core identity
    static let forestGreen = Color(
        red: 22/255,
        green: 63/255,
        blue: 53/255
    )

    static let deepGreen = Color(
        red: 32/255,
        green: 92/255,
        blue: 73/255
    )

    static let lime = Color(
        red: 211/255,
        green: 243/255,
        blue: 107/255
    )

    static let sage = Color(
        red: 169/255,
        green: 198/255,
        blue: 178/255
    )

    // Interactive accent
    static let accent = Color(
        light: deepGreen,
        dark: lime
    )

    // Semantic colors
    static let success = Color(
        light: Color(red: 0.12, green: 0.55, blue: 0.32),
        dark: Color(red: 0.35, green: 0.82, blue: 0.49)
    )

    static let warning = Color(
        light: Color(red: 0.78, green: 0.43, blue: 0.10),
        dark: Color(red: 1.0, green: 0.68, blue: 0.30)
    )

    static let destructive = Color(
        light: Color(red: 0.78, green: 0.22, blue: 0.22),
        dark: Color(red: 1.0, green: 0.38, blue: 0.38)
    )
}


// MARK: 3. Adaptive Interface Colors

enum LoggedInSurface {

    // Light mode
    static let lightBackground = Color(
        red: 245/255,
        green: 247/255,
        blue: 242/255
    )

    // Dark mode
    static let darkBackground = Color(
        red: 16/255,
        green: 23/255,
        blue: 20/255
    )

    static let background = Color(
        light: lightBackground,
        dark: darkBackground
    )

    static let primary = Color(
        light: .white,
        dark: Color(red: 25/255, green: 35/255, blue: 30/255)
    )

    static let elevated = Color(
        light: Color(red: 250/255, green: 251/255, blue: 248/255),
        dark: Color(red: 32/255, green: 45/255, blue: 38/255)
    )

    static let border = Color(
        light: Color.black.opacity(0.07),
        dark: Color.white.opacity(0.09)
    )

    static let primaryText = Color(
        light: Color(red: 24/255, green: 33/255, blue: 29/255),
        dark: Color(red: 241/255, green: 245/255, blue: 241/255)
    )

    static let secondaryText = Color(
        light: Color(red: 105/255, green: 118/255, blue: 111/255),
        dark: Color(red: 164/255, green: 177/255, blue: 168/255)
    )

    static let mutedText = Color(
        light: Color(red: 145/255, green: 155/255, blue: 148/255),
        dark: Color(red: 125/255, green: 140/255, blue: 130/255)
    )
}


// MARK: 4. Typography

enum LoggedInTypography {

    static let largeTitle = Font.system(
        size: 32,
        weight: .bold,
        design: .rounded
    )

    static let title = Font.system(
        size: 26,
        weight: .bold
    )

    static let sectionTitle = Font.system(
        size: 22,
        weight: .semibold
    )

    static let cardTitle = Font.system(
        size: 18,
        weight: .semibold
    )

    static let body = Font.system(
        size: 16,
        weight: .regular
    )

    static let bodyMedium = Font.system(
        size: 16,
        weight: .medium
    )

    static let caption = Font.system(
        size: 14,
        weight: .regular
    )

    static let small = Font.system(
        size: 12,
        weight: .medium
    )

    static let statistic = Font.system(
        size: 36,
        weight: .bold,
        design: .rounded
    )
}


// MARK: 5. Spacing

enum LoggedInSpacing {

    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
    static let xxxl: CGFloat = 40

}


// MARK: 6. Corner Radius

enum LoggedInRadius {

    static let small: CGFloat = 10
    static let medium: CGFloat = 14
    static let card: CGFloat = 18
    static let large: CGFloat = 22
    static let feature: CGFloat = 26

}


// MARK: 7. Backward Compatibility
// Existing screens can continue using these tokens.
// We will gradually migrate them to LoggedIn naming.

extension Color {

    static let setflowAccent = LoggedInColors.accent

    static let setflowRest = LoggedInColors.warning

    static let setflowSuccess = LoggedInColors.success

    static let cardPrimary = LoggedInSurface.primary

    static let cardSelected = LoggedInColors.lime.opacity(0.14)

    static let cardBorder = LoggedInSurface.border

    static let setflowBg = LoggedInSurface.background

    static let setflowBgCard = LoggedInSurface.primary

    static let setflowBgGradientTop = LoggedInSurface.background

    static let setflowBgGradientBottom = LoggedInSurface.primary

}


// MARK: 8. Reusable Card Styling

extension View {

    func setflowCard(selected: Bool = false) -> some View {

        self
            .background(
                RoundedRectangle(
                    cornerRadius: LoggedInRadius.card
                )
                .fill(
                    selected
                    ? Color.cardSelected
                    : Color.cardPrimary
                )
                .overlay(
                    RoundedRectangle(
                        cornerRadius: LoggedInRadius.card
                    )
                    .stroke(
                        selected
                        ? LoggedInColors.lime.opacity(0.45)
                        : Color.cardBorder,
                        lineWidth: 1
                    )
                )
            )
    }


    func setflowScreenBackground() -> some View {

        self.background(
            LinearGradient(
                colors: [
                    Color.setflowBgGradientTop,
                    Color.setflowBgGradientBottom
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }
}
