import WidgetKit
import SwiftUI

// MARK: - SETFLOW DESIGN SYSTEM

enum SetflowWidgetStyle {

    // Core palette
    static let graphite = Color(
        red: 23.0 / 255.0,
        green: 26.0 / 255.0,
        blue: 24.0 / 255.0
    )

    static let forest = Color(
        red: 34.0 / 255.0,
        green: 42.0 / 255.0,
        blue: 37.0 / 255.0
    )

    static let sage = Color(
        red: 135.0 / 255.0,
        green: 153.0 / 255.0,
        blue: 133.0 / 255.0
    )

    static let lime = Color(
        red: 195.0 / 255.0,
        green: 214.0 / 255.0,
        blue: 107.0 / 255.0
    )

    static let ivory = Color(
        red: 240.0 / 255.0,
        green: 240.0 / 255.0,
        blue: 232.0 / 255.0
    )

    static let slate = Color(
        red: 146.0 / 255.0,
        green: 154.0 / 255.0,
        blue: 147.0 / 255.0
    )

    // Background
    static let background = LinearGradient(
        colors: [graphite, forest],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Typography
    static let brandFont = Font.system(
        size: 10,
        weight: .heavy,
        design: .rounded
    )

    static let metricFont = Font.system(
        size: 43,
        weight: .bold,
        design: .rounded
    )

    static let captionFont = Font.system(
        size: 10,
        weight: .medium
    )
}

// MARK: - Timeline Entry

struct SetflowEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

// MARK: - Provider

struct SetflowProvider: TimelineProvider {

    func placeholder(in context: Context) -> SetflowEntry {
        SetflowEntry(date: Date(), snapshot: SharedDataReader.loadSnapshot())
    }

    func getSnapshot(in context: Context, completion: @escaping (SetflowEntry) -> Void) {
        completion(SetflowEntry(date: Date(), snapshot: SharedDataReader.loadSnapshot()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SetflowEntry>) -> Void) {
        let snapshot = SharedDataReader.loadSnapshot()
        let entry = SetflowEntry(date: Date(), snapshot: snapshot)

        // Refresh at midnight so "done today" resets correctly
        let midnight = Calendar.current.startOfDay(
            for: Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        )

        let timeline = Timeline(entries: [entry], policy: .after(midnight))
        completion(timeline)
    }
}

// MARK: - SMALL WIDGET — SETFLOW IDENTITY

struct SmallWidgetView: View {

    let snapshot: WidgetSnapshot

    @Environment(\.widgetRenderingMode)
    private var renderingMode

    private var isFullColor: Bool {
        renderingMode == .fullColor
    }

    private var totalExercises: Int {
        snapshot.exercises.count
    }

    private var completedExercises: Int {
        snapshot.exercises.filter(\.doneToday).count
    }

    private var progress: Double {
        guard totalExercises > 0 else { return 0 }

        return Double(completedExercises) /
               Double(totalExercises)
    }

    private var progressText: String {
        "\(completedExercises)/\(totalExercises)"
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 0) {

            // MARK: Brand Header

            HStack {

                Text("LOGGEDIN")
                    .font(SetflowWidgetStyle.brandFont)
                    .tracking(2)
                    .foregroundStyle(
                        isFullColor
                        ? SetflowWidgetStyle.sage
                        : .primary
                    )

                Spacer()

                // Original three-bar brand motif
                SetflowBarMark()
                    .frame(width: 15, height: 18)
            }

            Spacer(minLength: 8)

            // MARK: Streak Metric

            VStack(alignment: .leading, spacing: -3) {

                Text("YOUR STREAK")
                    .font(.system(size: 9, weight: .semibold))
                    .tracking(1.5)
                    .foregroundStyle(
                        isFullColor
                        ? SetflowWidgetStyle.slate
                        : .secondary
                    )

                HStack(alignment: .firstTextBaseline, spacing: 5) {

                    Text("\(snapshot.streak)")
                        .font(SetflowWidgetStyle.metricFont)
                        .foregroundStyle(
                            isFullColor
                            ? SetflowWidgetStyle.ivory
                            : .primary
                        )
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)

                    Text(snapshot.streak == 1 ? "DAY" : "DAYS")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1)
                        .foregroundStyle(
                            isFullColor
                            ? SetflowWidgetStyle.sage
                            : .secondary
                        )
                }
            }

            Spacer(minLength: 10)

            // MARK: Daily Progress

            VStack(alignment: .leading, spacing: 7) {

                HStack {

                    Text("TODAY")
                        .font(.system(size: 9, weight: .bold))
                        .tracking(1)
                        .foregroundStyle(
                            isFullColor
                            ? SetflowWidgetStyle.slate
                            : .secondary
                        )

                    Spacer()

                    Text(progressText)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(
                            isFullColor
                            ? SetflowWidgetStyle.lime
                            : .primary
                        )
                        .widgetAccentable()
                }

                GeometryReader { geometry in

                    ZStack(alignment: .leading) {

                        Capsule()
                            .fill(
                                isFullColor
                                ? Color.white.opacity(0.12)
                                : Color.secondary.opacity(0.2)
                            )

                        Capsule()
                            .fill(
                                isFullColor
                                ? SetflowWidgetStyle.lime
                                : Color.primary
                            )
                            .frame(
                                width: geometry.size.width * progress
                            )
                    }
                }
                .frame(height: 5)
                .widgetAccentable()
            }

            Spacer(minLength: 9)

            // MARK: Footer

            HStack(spacing: 5) {

                Circle()
                    .fill(
                        completedExercises == totalExercises &&
                        totalExercises > 0
                        ? SetflowWidgetStyle.lime
                        : SetflowWidgetStyle.sage
                    )
                    .frame(width: 5, height: 5)
                    .widgetAccentable()

                Text(footerText)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(
                        isFullColor
                        ? SetflowWidgetStyle.slate
                        : .secondary
                    )
                    .lineLimit(1)

                Spacer(minLength: 0)
            }
        }
        .padding(15)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .leading
        )
        .containerBackground(for: .widget) {

            if isFullColor {
                SetflowWidgetStyle.background
            } else {
                Color.clear
            }
        }
    }

    private var footerText: String {

        guard totalExercises > 0 else {
            return "Add your exercises"
        }

        if completedExercises == totalExercises {
            return "Daily target complete"
        }

        if completedExercises == 0 {
            return "Ready when you are"
        }

        return "Keep the momentum"
    }
}
// MARK: - Medium Widget — Daily Training Overview

struct MediumWidgetView: View {
    let snapshot: WidgetSnapshot

    @Environment(\.widgetRenderingMode) private var renderingMode

    private var isFullColor: Bool { renderingMode == .fullColor }
    private var total: Int { snapshot.exercises.count }
    private var done: Int { snapshot.exercises.filter(\.doneToday).count }
    private var progress: Double {
        guard total > 0 else { return 0 }
        return Double(done) / Double(total)
    }

    var body: some View {
        HStack(spacing: 0) {
            // Streak and daily completion
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 6) {
                    SetflowBarMark()
                        .frame(width: 15, height: 17)

                    Text("LOGGEDIN")
                        .font(.system(size: 10, weight: .heavy, design: .rounded))
                        .tracking(1.8)
                        .foregroundStyle(isFullColor ? SetflowWidgetStyle.sage : .secondary)
                }

                Spacer(minLength: 8)

                Text("\(snapshot.streak)")
                    .font(.system(size: 43, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(isFullColor ? SetflowWidgetStyle.ivory : .primary)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)

                Text("DAY STREAK")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1.2)
                    .foregroundStyle(isFullColor ? SetflowWidgetStyle.sage : .secondary)

                Spacer(minLength: 9)

                HStack(spacing: 5) {
                    Text("\(done)/\(total)")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(isFullColor ? SetflowWidgetStyle.lime : .primary)
                        .widgetAccentable()

                    Text("TODAY")
                        .font(.system(size: 9, weight: .semibold))
                        .tracking(0.8)
                        .foregroundStyle(isFullColor ? SetflowWidgetStyle.slate : .secondary)
                }

                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(isFullColor ? Color.white.opacity(0.13) : Color.secondary.opacity(0.2))

                        Capsule()
                            .fill(isFullColor ? SetflowWidgetStyle.lime : Color.primary)
                            .frame(width: geometry.size.width * progress)
                    }
                }
                .frame(height: 5)
                .padding(.top, 5)
                .widgetAccentable()
            }
            .frame(width: 112, alignment: .leading)
            .padding(.leading, 15)
            .padding(.vertical, 13)

            Rectangle()
                .fill(isFullColor ? Color.white.opacity(0.12) : Color.secondary.opacity(0.18))
                .frame(width: 1)
                .padding(.vertical, 14)
                .padding(.horizontal, 12)

            // Exercise checklist
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("TODAY'S PLAN")
                        .font(.system(size: 9, weight: .bold))
                        .tracking(1.2)
                        .foregroundStyle(isFullColor ? SetflowWidgetStyle.slate : .secondary)

                    Spacer()

                    Text(total == 0 ? "—" : "\(Int(progress * 100))%")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(isFullColor ? SetflowWidgetStyle.lime : .primary)
                        .widgetAccentable()
                }
                .padding(.bottom, 5)

                if snapshot.exercises.isEmpty {
                    Spacer()
                    Text("Add exercises in LoggedIn to build today's plan.")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(isFullColor ? SetflowWidgetStyle.slate : .secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                } else {
                    ForEach(Array(snapshot.exercises.prefix(4).enumerated()), id: \.offset) { index, exercise in
                        MediumExerciseRow(exercise: exercise, isFullColor: isFullColor)

                        if index < min(snapshot.exercises.count, 4) - 1 {
                            Rectangle()
                                .fill(isFullColor ? Color.white.opacity(0.08) : Color.secondary.opacity(0.15))
                                .frame(height: 1)
                        }
                    }
                    Spacer(minLength: 0)
                }
            }
            .padding(.trailing, 14)
            .padding(.vertical, 13)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(for: .widget) {
            if isFullColor {
                SetflowWidgetStyle.background
            } else {
                Color.clear
            }
        }
    }
}

// MARK: - Shared Setflow Three-Bar Motif

struct SetflowBarMark: View {
    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            Capsule().fill(SetflowWidgetStyle.lime).frame(width: 3, height: 7)
            Capsule().fill(SetflowWidgetStyle.lime.opacity(0.75)).frame(width: 3, height: 12)
            Capsule().fill(SetflowWidgetStyle.lime.opacity(0.48)).frame(width: 3, height: 17)
        }
        .widgetAccentable()
    }
}

// MARK: - Medium Exercise Row

struct MediumExerciseRow: View {
    let exercise: WidgetSnapshot.ExerciseRow
    let isFullColor: Bool

    var body: some View {
        HStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(
                        exercise.doneToday
                        ? (isFullColor ? SetflowWidgetStyle.lime.opacity(0.18) : Color.primary.opacity(0.12))
                        : (isFullColor ? Color.white.opacity(0.07) : Color.secondary.opacity(0.10))
                    )

                Image(systemName: exercise.doneToday ? "checkmark" : "plus")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(
                        exercise.doneToday
                        ? (isFullColor ? SetflowWidgetStyle.lime : Color.primary)
                        : (isFullColor ? SetflowWidgetStyle.slate : Color.secondary)
                    )
            }
            .frame(width: 23, height: 23)
            .widgetAccentable()

            VStack(alignment: .leading, spacing: 1) {
                Text(exercise.name)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(
                        isFullColor
                        ? (exercise.doneToday ? SetflowWidgetStyle.ivory : SetflowWidgetStyle.ivory.opacity(0.78))
                        : (exercise.doneToday ? Color.primary : Color.primary.opacity(0.78))
                    )
                    .lineLimit(1)

                Text("\(exercise.sets) sets  ·  \(exercise.reps) reps")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(isFullColor ? SetflowWidgetStyle.slate : .secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 5)
    }
}

// MARK: - Widget Definition

struct SetflowWidget: Widget {
    let kind: String = "SetflowWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SetflowProvider()) { entry in
            SetflowWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("LoggedIn")
        .description("Your streak and today's exercises.")
        .supportedFamilies([
            .systemSmall, .systemMedium,
            .accessoryCircular, .accessoryRectangular, .accessoryInline
        ])
    }
}

// MARK: - Entry View (router)

struct SetflowWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: SetflowEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(snapshot: entry.snapshot)
        case .systemMedium:
            MediumWidgetView(snapshot: entry.snapshot)
        case .accessoryCircular:
            LockScreenCircularView(snapshot: entry.snapshot)
        case .accessoryRectangular:
            LockScreenRectangularView(snapshot: entry.snapshot)
        case .accessoryInline:
            LockScreenInlineView(snapshot: entry.snapshot)
        default:
            SmallWidgetView(snapshot: entry.snapshot)
        }
    }
}

// MARK: - Lock Screen — Circular

struct LockScreenCircularView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()

            VStack(spacing: 2) {
                SetflowBarMark()
                    .frame(width: 16, height: 15)

                Text("\(snapshot.streak)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
            }
        }
        .containerBackground(.clear, for: .widget)
    }
}

// MARK: - Lock Screen — Rectangular

struct LockScreenRectangularView: View {
    let snapshot: WidgetSnapshot

    private var total: Int { snapshot.exercises.count }
    private var done: Int { snapshot.exercises.filter(\.doneToday).count }
    private var progress: Double {
        guard total > 0 else { return 0 }
        return Double(done) / Double(total)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 5) {
                SetflowBarMark()
                    .frame(width: 12, height: 12)

                Text("LOGGEDIN")
                    .font(.system(size: 9, weight: .heavy))
                    .tracking(1.3)

                Spacer(minLength: 4)

                Text("\(snapshot.streak)D")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .widgetAccentable()
            }

            HStack(spacing: 5) {
                Text(total == 0 ? "No plan yet" : "\(done) OF \(total) COMPLETE")
                    .font(.system(size: 9, weight: .semibold))
                    .tracking(0.5)
                    .lineLimit(1)

                Spacer(minLength: 0)

                Text(total > 0 ? "\(Int(progress * 100))%" : "—")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .widgetAccentable()
            }
            .opacity(0.85)

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.primary.opacity(0.2))
                    Capsule()
                        .fill(Color.primary)
                        .frame(width: geometry.size.width * progress)
                        .widgetAccentable()
                }
            }
            .frame(height: 4)
        }
        .containerBackground(.clear, for: .widget)
    }
}

// MARK: - Lock Screen — Inline

struct LockScreenInlineView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        let total = snapshot.exercises.count
        let done = snapshot.exercises.filter(\.doneToday).count

        Label {
            if total > 0 {
                Text("\(snapshot.streak)d streak · \(done)/\(total) today")
            } else {
                Text("\(snapshot.streak)d LoggedIn streak")
            }
        } icon: {
            Image(systemName: "figure.strengthtraining.traditional")
        }
        .containerBackground(.clear, for: .widget)
    }
}

// MARK: - Previews

#Preview("Small", as: .systemSmall) {
    SetflowWidget()
} timeline: {
    SetflowEntry(
        date: .now,
        snapshot: WidgetSnapshot(
            streak: 5,
            completedToday: 1,
            exercises: [
                .init(name: "Push-ups",       sets: 4, reps: 12, doneToday: true),
                .init(name: "Russian Twists",  sets: 4, reps: 10, doneToday: false),
                .init(name: "Plank",           sets: 3, reps: 60, doneToday: false)
            ],
            updatedAt: .now
        )
    )
}

#Preview("Medium", as: .systemMedium) {
    SetflowWidget()
} timeline: {
    SetflowEntry(
        date: .now,
        snapshot: WidgetSnapshot(
            streak: 5,
            completedToday: 2,
            exercises: [
                .init(name: "Push-ups",       sets: 4, reps: 12, doneToday: true),
                .init(name: "Russian Twists",  sets: 4, reps: 10, doneToday: true),
                .init(name: "Plank",           sets: 3, reps: 60, doneToday: false),
                .init(name: "Jumping Jacks",   sets: 2, reps: 20, doneToday: false)
            ],
            updatedAt: .now
        )
    )
}

#Preview("Lock Screen Circular", as: .accessoryCircular) {
    SetflowWidget()
} timeline: {
    SetflowEntry(
        date: .now,
        snapshot: WidgetSnapshot(
            streak: 12,
            completedToday: 1,
            exercises: [.init(name: "Push-ups", sets: 4, reps: 12, doneToday: true)],
            updatedAt: .now
        )
    )
}

#Preview("Lock Screen Rectangular", as: .accessoryRectangular) {
    SetflowWidget()
} timeline: {
    SetflowEntry(
        date: .now,
        snapshot: WidgetSnapshot(
            streak: 12,
            completedToday: 1,
            exercises: [
                .init(name: "Push-ups",      sets: 4, reps: 12, doneToday: true),
                .init(name: "Russian Twists", sets: 4, reps: 10, doneToday: false)
            ],
            updatedAt: .now
        )
    )
}

#Preview("Lock Screen Inline", as: .accessoryInline) {
    SetflowWidget()
} timeline: {
    SetflowEntry(
        date: .now,
        snapshot: WidgetSnapshot(
            streak: 12,
            completedToday: 1,
            exercises: [
                .init(name: "Push-ups",      sets: 4, reps: 12, doneToday: true),
                .init(name: "Russian Twists", sets: 4, reps: 10, doneToday: false)
            ],
            updatedAt: .now
        )
    )
}
