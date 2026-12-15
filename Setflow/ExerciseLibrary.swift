import Foundation

// MARK: - Preset Exercise

struct PresetExercise: Codable, Identifiable {
    let id: UUID
    let name: String
    let category: String
    let sets: Int
    let reps: Int
    let restSeconds: Int
    let trackingType: String
    let defaultWeight: Double

    init(name: String, category: String, sets: Int, reps: Int,
         restSeconds: Int, trackingType: ExerciseTrackingType, defaultWeight: Double = 0) {
        self.id            = UUID()
        self.name          = name
        self.category      = category
        self.sets          = sets
        self.reps          = reps
        self.restSeconds   = restSeconds
        self.trackingType  = trackingType.rawValue
        self.defaultWeight = defaultWeight
    }

    var tracking: ExerciseTrackingType {
        ExerciseTrackingType(rawValue: trackingType) ?? .bodyweight
    }

    var targetDescription: String {
        "\(reps) reps"
    }

    var doseDescription: String {
        "\(sets) rounds · \(targetDescription) · \(restSeconds)s rest"
    }

    func toExercise(sortOrder: Int) -> Exercise {
        Exercise(
            name: name, sets: sets, reps: reps,
            restSeconds: restSeconds, sortOrder: sortOrder,
            trackingType: tracking, defaultWeight: defaultWeight
        )
    }
}

// MARK: - Library

enum ExerciseLibrary {

    static let categories = ["Start Here", "Chest", "Back", "Shoulders", "Arms", "Legs", "Core", "Cardio", "Full Body"]

    static let presets: [PresetExercise] = [
        // START HERE — gentle, equipment-free options for new exercisers
        PresetExercise(name: "Wall Push-ups", category: "Start Here", sets: 2, reps: 8, restSeconds: 45, trackingType: .bodyweight),
        PresetExercise(name: "Chair Squats", category: "Start Here", sets: 2, reps: 8, restSeconds: 45, trackingType: .bodyweight),
        PresetExercise(name: "Glute Bridge", category: "Start Here", sets: 2, reps: 10, restSeconds: 45, trackingType: .bodyweight),
        PresetExercise(name: "Standing March", category: "Start Here", sets: 2, reps: 20, restSeconds: 30, trackingType: .bodyweight),

        // CHEST
        PresetExercise(name: "Push-ups",          category: "Chest",     sets: 4, reps: 15, restSeconds: 60,  trackingType: .bodyweight),
        PresetExercise(name: "Bench Press",        category: "Chest",     sets: 4, reps: 8,  restSeconds: 90,  trackingType: .weighted, defaultWeight: 40),
        PresetExercise(name: "Incline DB Press",   category: "Chest",     sets: 3, reps: 10, restSeconds: 75,  trackingType: .weighted, defaultWeight: 20),
        PresetExercise(name: "Chest Dips",         category: "Chest",     sets: 3, reps: 12, restSeconds: 60,  trackingType: .bodyweight),
        PresetExercise(name: "Cable Flye",         category: "Chest",     sets: 3, reps: 12, restSeconds: 60,  trackingType: .weighted, defaultWeight: 15),
        PresetExercise(name: "Decline Push-ups",   category: "Chest",     sets: 3, reps: 15, restSeconds: 45,  trackingType: .bodyweight),

        // BACK
        PresetExercise(name: "Pull-ups",           category: "Back",      sets: 3, reps: 8,  restSeconds: 90,  trackingType: .bodyweight),
        PresetExercise(name: "Barbell Row",        category: "Back",      sets: 4, reps: 8,  restSeconds: 90,  trackingType: .weighted, defaultWeight: 50),
        PresetExercise(name: "DB Row",             category: "Back",      sets: 3, reps: 10, restSeconds: 60,  trackingType: .weighted, defaultWeight: 20),
        PresetExercise(name: "Lat Pulldown",       category: "Back",      sets: 3, reps: 12, restSeconds: 60,  trackingType: .weighted, defaultWeight: 40),
        PresetExercise(name: "Seated Cable Row",   category: "Back",      sets: 3, reps: 12, restSeconds: 60,  trackingType: .weighted, defaultWeight: 35),
        PresetExercise(name: "Deadlift",           category: "Back",      sets: 3, reps: 5,  restSeconds: 120, trackingType: .weighted, defaultWeight: 60),

        // SHOULDERS
        PresetExercise(name: "Overhead Press",     category: "Shoulders", sets: 4, reps: 8,  restSeconds: 90,  trackingType: .weighted, defaultWeight: 30),
        PresetExercise(name: "DB Shoulder Press",  category: "Shoulders", sets: 3, reps: 10, restSeconds: 75,  trackingType: .weighted, defaultWeight: 15),
        PresetExercise(name: "Lateral Raises",     category: "Shoulders", sets: 3, reps: 15, restSeconds: 45,  trackingType: .weighted, defaultWeight: 8),
        PresetExercise(name: "Front Raises",       category: "Shoulders", sets: 3, reps: 12, restSeconds: 45,  trackingType: .weighted, defaultWeight: 8),
        PresetExercise(name: "Face Pulls",         category: "Shoulders", sets: 3, reps: 15, restSeconds: 45,  trackingType: .weighted, defaultWeight: 15),
        PresetExercise(name: "Pike Push-ups",      category: "Shoulders", sets: 3, reps: 12, restSeconds: 60,  trackingType: .bodyweight),

        // ARMS
        PresetExercise(name: "Bicep Curl",         category: "Arms",      sets: 3, reps: 12, restSeconds: 60,  trackingType: .weighted, defaultWeight: 12),
        PresetExercise(name: "Hammer Curl",        category: "Arms",      sets: 3, reps: 12, restSeconds: 60,  trackingType: .weighted, defaultWeight: 12),
        PresetExercise(name: "Tricep Dips",        category: "Arms",      sets: 3, reps: 12, restSeconds: 60,  trackingType: .bodyweight),
        PresetExercise(name: "Tricep Pushdown",    category: "Arms",      sets: 3, reps: 15, restSeconds: 45,  trackingType: .weighted, defaultWeight: 15),
        PresetExercise(name: "Skull Crushers",     category: "Arms",      sets: 3, reps: 10, restSeconds: 60,  trackingType: .weighted, defaultWeight: 15),
        PresetExercise(name: "Chin-ups",           category: "Arms",      sets: 3, reps: 8,  restSeconds: 90,  trackingType: .bodyweight),

        // LEGS
        PresetExercise(name: "Barbell Squat",      category: "Legs",      sets: 4, reps: 8,  restSeconds: 120, trackingType: .weighted, defaultWeight: 60),
        PresetExercise(name: "DB Goblet Squat",    category: "Legs",      sets: 3, reps: 12, restSeconds: 75,  trackingType: .weighted, defaultWeight: 20),
        PresetExercise(name: "Bodyweight Squat",   category: "Legs",      sets: 4, reps: 20, restSeconds: 45,  trackingType: .bodyweight),
        PresetExercise(name: "Romanian Deadlift",  category: "Legs",      sets: 3, reps: 10, restSeconds: 90,  trackingType: .weighted, defaultWeight: 40),
        PresetExercise(name: "Leg Press",          category: "Legs",      sets: 3, reps: 12, restSeconds: 90,  trackingType: .weighted, defaultWeight: 60),
        PresetExercise(name: "Walking Lunges",     category: "Legs",      sets: 3, reps: 12, restSeconds: 60,  trackingType: .weighted, defaultWeight: 12),
        PresetExercise(name: "Bulgarian Split Squat", category: "Legs",   sets: 3, reps: 10, restSeconds: 75,  trackingType: .weighted, defaultWeight: 15),
        PresetExercise(name: "Calf Raises",        category: "Legs",      sets: 4, reps: 20, restSeconds: 45,  trackingType: .weighted, defaultWeight: 20),
        PresetExercise(name: "Glute Bridge",       category: "Legs",      sets: 3, reps: 15, restSeconds: 45,  trackingType: .bodyweight),

        // CORE
        PresetExercise(name: "Plank",              category: "Core",      sets: 3, reps: 45, restSeconds: 45,  trackingType: .bodyweight),
        PresetExercise(name: "Crunches",           category: "Core",      sets: 3, reps: 20, restSeconds: 30,  trackingType: .bodyweight),
        PresetExercise(name: "Russian Twists",     category: "Core",      sets: 3, reps: 20, restSeconds: 30,  trackingType: .bodyweight),
        PresetExercise(name: "Leg Raises",         category: "Core",      sets: 3, reps: 15, restSeconds: 45,  trackingType: .bodyweight),
        PresetExercise(name: "Mountain Climbers",  category: "Core",      sets: 3, reps: 30, restSeconds: 30,  trackingType: .bodyweight),
        PresetExercise(name: "Ab Wheel Rollout",   category: "Core",      sets: 3, reps: 10, restSeconds: 60,  trackingType: .bodyweight),
        PresetExercise(name: "Side Plank",         category: "Core",      sets: 3, reps: 30, restSeconds: 30,  trackingType: .bodyweight),

        // CARDIO
        PresetExercise(name: "Jumping Jacks",      category: "Cardio",    sets: 3, reps: 40, restSeconds: 30,  trackingType: .bodyweight),
        PresetExercise(name: "Burpees",            category: "Cardio",    sets: 3, reps: 15, restSeconds: 60,  trackingType: .bodyweight),
        PresetExercise(name: "High Knees",         category: "Cardio",    sets: 3, reps: 40, restSeconds: 30,  trackingType: .bodyweight),
        PresetExercise(name: "Jump Rope",          category: "Cardio",    sets: 5, reps: 60, restSeconds: 30,  trackingType: .bodyweight),
        PresetExercise(name: "Box Jumps",          category: "Cardio",    sets: 3, reps: 10, restSeconds: 60,  trackingType: .bodyweight),

        // FULL BODY
        PresetExercise(name: "KB Swings",          category: "Full Body", sets: 4, reps: 20, restSeconds: 60,  trackingType: .weighted, defaultWeight: 16),
        PresetExercise(name: "Thrusters",          category: "Full Body", sets: 3, reps: 15, restSeconds: 75,  trackingType: .weighted, defaultWeight: 15),
        PresetExercise(name: "Clean & Press",      category: "Full Body", sets: 3, reps: 8,  restSeconds: 90,  trackingType: .weighted, defaultWeight: 30),
        PresetExercise(name: "Renegade Row",       category: "Full Body", sets: 3, reps: 10, restSeconds: 75,  trackingType: .weighted, defaultWeight: 12),
        PresetExercise(name: "Turkish Get-up",     category: "Full Body", sets: 3, reps: 5,  restSeconds: 90,  trackingType: .weighted, defaultWeight: 12),
    ]

    static func presets(for category: String) -> [PresetExercise] {
        presets.filter { $0.category == category }
    }

    static func search(_ query: String) -> [PresetExercise] {
        guard !query.isEmpty else { return presets }
        return presets.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    static func guidance(for exercise: PresetExercise) -> ExerciseGuidance {
        switch exercise.name {
        case "Wall Push-ups":
            return ExerciseGuidance(
                focus: "Chest, shoulders and arms",
                equipment: "A clear wall",
                steps: [
                    "Stand an arm's length from a wall and place your hands at chest height.",
                    "Bend your elbows to bring your chest toward the wall.",
                    "Press the wall away to return to your starting position."
                ],
                cue: "Keep your body in one comfortable, steady line.",
                easierOption: "Stand closer to the wall.",
                nextStep: "When ready, try an incline push-up against a sturdy counter."
            )
        case "Chair Squats":
            return ExerciseGuidance(
                focus: "Legs and glutes",
                equipment: "A sturdy chair",
                steps: [
                    "Stand in front of the chair with your feet about hip-width apart.",
                    "Reach your hips back and bend your knees to lightly touch the chair.",
                    "Press through your feet to stand tall again."
                ],
                cue: "Move slowly and keep your feet planted.",
                easierOption: "Use a higher chair or a smaller range of motion.",
                nextStep: "When ready, try the same movement without the chair."
            )
        case "Glute Bridge":
            return ExerciseGuidance(
                focus: "Glutes and hips",
                equipment: "No equipment",
                steps: [
                    "Lie on your back with knees bent and feet flat on the floor.",
                    "Gently tighten your glutes and lift your hips a comfortable amount.",
                    "Lower your hips with control and repeat."
                ],
                cue: "Keep the movement smooth; avoid arching your lower back.",
                easierOption: "Lift your hips only part of the way.",
                nextStep: "When ready, pause briefly at the top of each repetition."
            )
        case "Standing March":
            return ExerciseGuidance(
                focus: "Legs and steady movement",
                equipment: "No equipment",
                steps: [
                    "Stand tall with your feet comfortably apart.",
                    "Lift one knee a little, then place your foot back down.",
                    "Alternate sides at a pace that feels comfortable."
                ],
                cue: "Stand near a stable support if you would like extra balance.",
                easierOption: "Hold a steady surface and make the steps smaller.",
                nextStep: "When ready, lift your knees a little higher."
            )
        case "Push-ups":
            return ExerciseGuidance(
                focus: "Chest, shoulders and arms",
                equipment: "Bodyweight",
                steps: [
                    "Place your hands on the floor slightly wider than your shoulders.",
                    "Keep your body steady as you bend your elbows and lower with control.",
                    "Press the floor away to return to the top."
                ],
                cue: "Keep your hips from sagging as you move.",
                easierOption: "Try wall push-ups or use a sturdy incline.",
                nextStep: "When ready, lower for a little longer on each repetition."
            )
        case "Bodyweight Squat":
            return ExerciseGuidance(
                focus: "Legs and glutes",
                equipment: "No equipment",
                steps: [
                    "Stand with your feet about shoulder-width apart.",
                    "Reach your hips back and bend your knees as if sitting into a chair.",
                    "Press through your feet to stand, keeping the movement controlled."
                ],
                cue: "Use a depth that feels comfortable and keep your feet grounded.",
                easierOption: "Practice sitting down to and standing up from a sturdy chair.",
                nextStep: "When ready, pause briefly near the bottom of the movement."
            )
        case "Jumping Jacks":
            return ExerciseGuidance(
                focus: "Full body and cardio",
                equipment: "No equipment",
                steps: [
                    "Stand tall with your arms by your sides.",
                    "Step or hop your feet apart as your arms lift outward.",
                    "Return to your starting stance and repeat at a steady pace."
                ],
                cue: "Stepping instead of hopping is a good lower-impact option.",
                easierOption: "Step one foot out at a time and keep the movement small.",
                nextStep: "When ready, use a slightly quicker pace while staying in control."
            )
        default:
            return ExerciseGuidance(
                focus: exercise.category,
                equipment: exercise.tracking == .weighted ? "Uses weights" : "Bodyweight",
                steps: [
                    "Set up in a stable, comfortable position.",
                    "Follow the target shown and move at a pace you can control.",
                    "Rest for the time shown before starting the next round."
                ],
                cue: "Smooth, controlled movement matters more than speed.",
                easierOption: nil,
                nextStep: nil
            )
        }
    }
}

struct ExerciseGuidance {
    let focus: String
    let equipment: String
    let steps: [String]
    let cue: String
    let easierOption: String?
    let nextStep: String?
}
