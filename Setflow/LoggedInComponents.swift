import SwiftUI

// MARK: - LOGGEDIN REUSABLE COMPONENTS


// MARK: 1. Primary Button

struct LoggedInPrimaryButton: View {

    let title: String
    var systemImage: String? = nil
    var isLoading: Bool = false
    var isDisabled: Bool = false
    var action: () -> Void

    var body: some View {

        Button {
            guard !isDisabled && !isLoading else { return }
            action()

        } label: {

            HStack(spacing: 10) {

                if isLoading {
                    ProgressView()
                        .tint(
                            Color(
                                light: .white,
                                dark: LoggedInColors.forestGreen
                            )
                        )

                } else if let systemImage {
                    Image(systemName: systemImage)
                }

                Text(title)
                    .font(.system(size: 16, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 54)
            .foregroundStyle(
                Color(
                    light: .white,
                    dark: LoggedInColors.forestGreen
                )
            )
            .background(
                LoggedInColors.accent,
                in: RoundedRectangle(
                    cornerRadius: LoggedInRadius.medium
                )
            )
        }
        .buttonStyle(LoggedInButtonStyle())
        .disabled(isDisabled || isLoading)
        .accessibilityHint("Double tap to \(title.lowercased())")
    }
}


// MARK: 2. Secondary Button

struct LoggedInSecondaryButton: View {

    let title: String
    var systemImage: String? = nil
    var action: () -> Void

    var body: some View {

        Button(action: action) {

            HStack(spacing: 8) {

                if let systemImage {
                    Image(systemName: systemImage)
                }

                Text(title)
                    .font(.system(size: 15, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 50)
            .foregroundStyle(LoggedInColors.accent)
            .background(
                LoggedInSurface.elevated,
                in: RoundedRectangle(
                    cornerRadius: LoggedInRadius.medium
                )
            )
            .overlay {
                RoundedRectangle(
                    cornerRadius: LoggedInRadius.medium
                )
                .stroke(
                    LoggedInSurface.border,
                    lineWidth: 1
                )
            }
        }
        .buttonStyle(LoggedInButtonStyle())
    }
}


// MARK: 3. Standard Card

struct LoggedInCard<Content: View>: View {

    var padding: CGFloat = LoggedInSpacing.lg
    var selected: Bool = false

    @ViewBuilder var content: () -> Content

    var body: some View {

        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(
                    cornerRadius: LoggedInRadius.card
                )
                .fill(
                    selected
                    ? LoggedInColors.lime.opacity(0.12)
                    : LoggedInSurface.primary
                )
            )
            .overlay {
                RoundedRectangle(
                    cornerRadius: LoggedInRadius.card
                )
                .stroke(
                    selected
                    ? LoggedInColors.lime.opacity(0.55)
                    : LoggedInSurface.border,
                    lineWidth: 1
                )
            }
    }
}


// MARK: 4. Feature Card

struct LoggedInFeatureCard<Content: View>: View {

    let eyebrow: String
    let title: String
    let subtitle: String

    @ViewBuilder var content: () -> Content

    var body: some View {

        VStack(alignment: .leading, spacing: 18) {

            Text(eyebrow.uppercased())
                .font(.system(size: 11, weight: .bold))
                .tracking(1.2)
                .foregroundStyle(LoggedInColors.lime)

            VStack(alignment: .leading, spacing: 6) {

                Text(title)
                    .font(.system(size: 23, weight: .bold))
                    .foregroundStyle(.white)

                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundStyle(.white.opacity(0.78))
                    .fixedSize(horizontal: false, vertical: true)
            }

            content()

        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [
                    LoggedInColors.forestGreen,
                    LoggedInColors.deepGreen
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(
                cornerRadius: LoggedInRadius.feature
            )
        )
    }
}


// MARK: 5. Section Header

struct LoggedInSectionHeader: View {

    let title: String
    var subtitle: String? = nil

    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {

        HStack(alignment: .center) {

            VStack(alignment: .leading, spacing: 4) {

                Text(title)
                    .font(LoggedInTypography.sectionTitle)
                    .foregroundStyle(LoggedInSurface.primaryText)

                if let subtitle {
                    Text(subtitle)
                        .font(LoggedInTypography.caption)
                        .foregroundStyle(LoggedInSurface.secondaryText)
                }
            }

            Spacer()

            if let actionTitle, let action {

                Button(actionTitle, action: action)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(LoggedInColors.accent)
            }
        }
    }
}


// MARK: 6. Progress Indicator

struct LoggedInProgressIndicator: View {

    let progress: Double

    var height: CGFloat = 8
    var showPercentage: Bool = false

    private var normalizedProgress: Double {
        min(max(progress, 0), 1)
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 8) {

            GeometryReader { geometry in

                ZStack(alignment: .leading) {

                    Capsule()
                        .fill(LoggedInSurface.border)

                    Capsule()
                        .fill(LoggedInColors.accent)
                        .frame(
                            width: geometry.size.width *
                            normalizedProgress
                        )
                }
            }
            .frame(height: height)
            .accessibilityElement()
            .accessibilityLabel("Progress")
            .accessibilityValue(
                "\(Int(normalizedProgress * 100)) percent"
            )

            if showPercentage {

                Text("\(Int(normalizedProgress * 100))%")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(LoggedInSurface.secondaryText)
            }
        }
        .animation(
            .easeInOut(duration: 0.35),
            value: normalizedProgress
        )
    }
}


// MARK: 7. Activity Badge

struct LoggedInActivityBadge: View {

    let title: String
    var systemImage: String? = nil
    var tint: Color = LoggedInColors.accent

    var body: some View {

        HStack(spacing: 5) {

            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 11, weight: .semibold))
            }

            Text(title)
                .font(.system(size: 12, weight: .semibold))
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .background(
            tint.opacity(0.12),
            in: Capsule()
        )
        .fixedSize()
    }
}


// MARK: 8. Shared Button Interaction Style

struct LoggedInButtonStyle: ButtonStyle {

    func makeBody(configuration: Configuration) -> some View {

        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(
                .easeOut(duration: 0.16),
                value: configuration.isPressed
            )
    }
}

#Preview("LoggedIn Components") {

    ScrollView {

        VStack(alignment: .leading, spacing: 20) {

            LoggedInSectionHeader(
                title: "Your Progress",
                subtitle: "You're building momentum",
                actionTitle: "See all",
                action: {}
            )

            LoggedInFeatureCard(
                eyebrow: "Today's Workout",
                title: "Full Body",
                subtitle: "15 minutes · No equipment"
            ) {

                LoggedInPrimaryButton(
                    title: "Start Workout",
                    systemImage: "play.fill",
                    action: {}
                )
            }

            LoggedInCard {

                VStack(alignment: .leading, spacing: 12) {

                    Text("Weekly Goal")
                        .font(LoggedInTypography.cardTitle)

                    LoggedInProgressIndicator(
                        progress: 0.65,
                        showPercentage: true
                    )

                    LoggedInActivityBadge(
                        title: "On Track",
                        systemImage: "checkmark.circle.fill"
                    )
                }
            }

            LoggedInPrimaryButton(
                title: "Continue",
                systemImage: "arrow.right",
                action: {}
            )

            LoggedInSecondaryButton(
                title: "Explore Exercises",
                systemImage: "figure.run",
                action: {}
            )
        }
        .padding()
    }
    .background(LoggedInSurface.background)
}
