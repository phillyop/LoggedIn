import SwiftUI

struct ExploreView: View {
    var vm: WorkoutViewModel

    @State private var selectedCategory = "Start Here"
    @State private var searchText = ""
    @State private var selectedExercise: PresetExercise?

    private var visibleExercises: [PresetExercise] {
        if !searchText.isEmpty {
            return ExerciseLibrary.search(searchText)
        }
        return ExerciseLibrary.presets(for: selectedCategory)
    }

    private var sectionTitle: String {
        searchText.isEmpty ? selectedCategory : "Search Results"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LoggedInSurface.background.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: LoggedInSpacing.xl) {
                        introduction
                            .padding(.horizontal)
                            .padding(.top, 8)

                        categoryPicker

                        VStack(alignment: .leading, spacing: LoggedInSpacing.md) {
                            LoggedInSectionHeader(
                                title: sectionTitle,
                                subtitle: searchText.isEmpty
                                    ? categoryDescription
                                    : "Choose a movement to start."
                            )
                            .padding(.horizontal)

                            if visibleExercises.isEmpty {
                                emptySearchState
                            } else {
                                LazyVStack(spacing: 10) {
                                    ForEach(visibleExercises) { exercise in
                                        exerciseCard(exercise)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    .padding(.bottom, 28)
                }
            }
            .navigationTitle("Explore")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search movements")
            .sheet(item: $selectedExercise) { exercise in
                ExerciseDetailView(exercise: exercise, vm: vm)
            }
        }
    }

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Find your next move")
                .font(LoggedInTypography.title)
                .foregroundStyle(LoggedInSurface.primaryText)

            Text("Start small, explore a focus, or choose a movement that fits today.")
                .font(LoggedInTypography.body)
                .foregroundStyle(LoggedInSurface.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            if selectedCategory == "Start Here" && searchText.isEmpty {
                Label("No equipment needed. Go at your own pace.", systemImage: "sparkle")
                    .font(LoggedInTypography.caption)
                    .foregroundStyle(LoggedInColors.accent)
                    .padding(.top, 4)
            }
        }
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ExerciseLibrary.categories, id: \.self) { category in
                    Button {
                        selectedCategory = category
                        searchText = ""
                        Haptics.selection()
                    } label: {
                        Text(category)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(
                                selectedCategory == category && searchText.isEmpty
                                ? Color(light: .white, dark: LoggedInColors.forestGreen)
                                : LoggedInSurface.secondaryText
                            )
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(
                                selectedCategory == category && searchText.isEmpty
                                ? LoggedInColors.accent
                                : LoggedInSurface.primary,
                                in: Capsule()
                            )
                            .overlay {
                                Capsule().stroke(LoggedInSurface.border, lineWidth: 1)
                            }
                    }
                    .buttonStyle(LoggedInButtonStyle())
                }
            }
            .padding(.horizontal)
        }
    }

    private var categoryDescription: String {
        switch selectedCategory {
        case "Start Here": return "A few simple, equipment-free ways to begin."
        case "Full Body": return "Movements that bring several areas together."
        case "Cardio": return "Get your heart moving at a pace that feels right."
        default: return "Explore movements for your \(selectedCategory.lowercased())."
        }
    }

    private func exerciseCard(_ exercise: PresetExercise) -> some View {
        LoggedInCard(padding: 14) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Image(systemName: exercise.tracking == .weighted
                          ? "dumbbell.fill"
                          : "figure.run")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(LoggedInColors.accent)
                        .frame(width: 44, height: 44)
                        .background(
                            LoggedInColors.accent.opacity(0.12),
                            in: RoundedRectangle(cornerRadius: 13)
                        )

                    VStack(alignment: .leading, spacing: 4) {
                        Text(exercise.name)
                            .font(LoggedInTypography.cardTitle)
                            .foregroundStyle(LoggedInSurface.primaryText)

                        Text("\(exercise.category) · \(exercise.tracking.label)")
                            .font(LoggedInTypography.caption)
                            .foregroundStyle(LoggedInSurface.secondaryText)
                    }

                    Spacer(minLength: 4)

                }

                Text(exercise.doseDescription)
                    .font(LoggedInTypography.caption)
                    .foregroundStyle(LoggedInSurface.secondaryText)

                HStack {
                    Spacer()

                    Button {
                        selectedExercise = exercise
                    } label: {
                        Text("Details")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(LoggedInColors.accent)
                    }
                    .buttonStyle(LoggedInButtonStyle())

                    Button {
                        Haptics.light()
                        vm.startWorkout(for: exercise.toExercise(sortOrder: 0))
                    } label: {
                        Label("Start", systemImage: "play.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(
                                Color(light: .white, dark: LoggedInColors.forestGreen)
                            )
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(LoggedInColors.accent, in: Capsule())
                    }
                    .buttonStyle(LoggedInButtonStyle())
                    .accessibilityHint("Starts this exercise now")
                }
            }
        }
    }

    private var emptySearchState: some View {
        ContentUnavailableView.search(text: searchText)
            .padding(.top, 24)
    }
}
