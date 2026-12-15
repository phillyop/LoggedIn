import SwiftUI

struct ExerciseDetailView: View {
    let exercise: PresetExercise
    var vm: WorkoutViewModel

    @Environment(\.dismiss) private var dismiss

    private var guidance: ExerciseGuidance {
        ExerciseLibrary.guidance(for: exercise)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: LoggedInSpacing.xl) {
                    overview
                    howTo
                    formCue
                    variations
                }
                .padding(.horizontal)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .background(LoggedInSurface.background)
            .navigationTitle(exercise.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(LoggedInColors.accent)
                }
            }
            .safeAreaInset(edge: .bottom) {
                LoggedInPrimaryButton(
                    title: "Start Exercise",
                    systemImage: "play.fill"
                ) {
                    Haptics.light()
                    vm.startWorkout(for: exercise.toExercise(sortOrder: 0))
                    dismiss()
                }
                .padding(.horizontal)
                .padding(.top, 10)
                .padding(.bottom, 8)
                .background(.ultraThinMaterial)
            }
        }
        .presentationDragIndicator(.visible)
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(exercise.doseDescription)
                .font(LoggedInTypography.cardTitle)
                .foregroundStyle(LoggedInSurface.primaryText)

            HStack(alignment: .top, spacing: 12) {
                detailItem(title: "Focus", value: guidance.focus, icon: "scope")
                detailItem(title: "Equipment", value: guidance.equipment, icon: "figure.strengthtraining.traditional")
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: LoggedInRadius.card)
                .fill(LoggedInSurface.primary)
                .overlay {
                    RoundedRectangle(cornerRadius: LoggedInRadius.card)
                        .stroke(LoggedInSurface.border, lineWidth: 1)
                }
        )
    }

    private func detailItem(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: icon)
                .font(LoggedInTypography.small)
                .foregroundStyle(LoggedInSurface.secondaryText)
            Text(value)
                .font(LoggedInTypography.caption.weight(.semibold))
                .foregroundStyle(LoggedInSurface.primaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var howTo: some View {
        VStack(alignment: .leading, spacing: 14) {
            LoggedInSectionHeader(
                title: "How to do it",
                subtitle: "Take each step at a comfortable pace."
            )

            ForEach(Array(guidance.steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            Color(light: .white, dark: LoggedInColors.forestGreen)
                        )
                        .frame(width: 26, height: 26)
                        .background(LoggedInColors.accent, in: Circle())

                    Text(step)
                        .font(LoggedInTypography.body)
                        .foregroundStyle(LoggedInSurface.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var formCue: some View {
        Label {
            VStack(alignment: .leading, spacing: 4) {
                Text("A helpful cue")
                    .font(LoggedInTypography.caption.weight(.semibold))
                    .foregroundStyle(LoggedInSurface.primaryText)
                Text(guidance.cue)
                    .font(LoggedInTypography.caption)
                    .foregroundStyle(LoggedInSurface.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } icon: {
            Image(systemName: "lightbulb.fill")
                .foregroundStyle(LoggedInColors.accent)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LoggedInColors.accent.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder
    private var variations: some View {
        if guidance.easierOption != nil || guidance.nextStep != nil {
            VStack(alignment: .leading, spacing: 12) {
                LoggedInSectionHeader(
                    title: "Make it your own",
                    subtitle: "Choose the version that feels right for you."
                )

                if let easierOption = guidance.easierOption {
                    variationRow(title: "An easier option", value: easierOption, icon: "arrow.down.right")
                }

                if let nextStep = guidance.nextStep {
                    variationRow(title: "When you feel ready", value: nextStep, icon: "arrow.up.right")
                }
            }
        }
    }

    private func variationRow(title: String, value: String, icon: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
                .foregroundStyle(LoggedInColors.accent)
                .frame(width: 24, height: 24)
                .background(LoggedInColors.accent.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(LoggedInTypography.caption.weight(.semibold))
                    .foregroundStyle(LoggedInSurface.primaryText)
                Text(value)
                    .font(LoggedInTypography.caption)
                    .foregroundStyle(LoggedInSurface.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LoggedInSurface.primary, in: RoundedRectangle(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(LoggedInSurface.border, lineWidth: 1)
        }
    }
}
