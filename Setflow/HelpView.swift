import SwiftUI

private struct HelpTopic: Identifiable {
    let id: String
    let title: String
    let summary: String
    let steps: [String]

    var searchableText: String {
        ([title, summary] + steps).joined(separator: " ")
    }
}

struct HelpView: View {
    @State private var searchText = ""

    private let topics: [HelpTopic] = [
        HelpTopic(
            id: "start",
            title: "Start your first workout",
            summary: "Choose a ready-made movement or build a simple routine.",
            steps: [
                "Open Home and choose the workout card, or open Explore to browse exercises.",
                "Use Start for a single exercise, or create a routine when you want several exercises in one session.",
                "Follow the set and rest prompts. Your completed work is saved to Progress → History."
            ]
        ),
        HelpTopic(
            id: "routines",
            title: "Exercises and routines",
            summary: "An exercise is one movement; a routine groups movements into a workout.",
            steps: [
                "Set an exercise's sets, reps, rest time, tracking type, and optional reminders when you create or edit it.",
                "Add exercises to a routine and arrange them in the order you want to do them.",
                "Routines do not have their own dates or times. Assign a routine to days through a Programme, or start it whenever you like."
            ]
        ),
        HelpTopic(
            id: "programmes",
            title: "Programmes",
            summary: "A Programme places routines and rest days into a repeating weekly structure for a set number of weeks.",
            steps: [
                "Open You → Programmes and create a programme. Choose a routine or rest day for each day in each week.",
                "Starting a programme starts it today. Its week advances in seven-day blocks, while each day follows its weekday assignment.",
                "Home follows the active Programme in preference to the exercise reminder plan. Programme rest days appear as rest days.",
                "After its final day, the Programme is marked complete. Home and streak calculations then fall back to your exercise reminders and Training Schedule. You can restart it from Programmes."
            ]
        ),
        HelpTopic(
            id: "schedule",
            title: "Training Schedule and reminders",
            summary: "Training Schedule sets general planned days for streaks. Exercise reminders set days and times for individual exercises.",
            steps: [
                "Training Schedule is under You → Training. Select the weekdays you generally plan to train; it does not assign a routine or set a time.",
                "When no Programme covers a date, the Training Schedule is used to decide which days count as planned training days for your streak. A Programme's own rest/training days take priority while it is in progress.",
                "Set exercise reminders by editing an exercise. Each exercise can have up to two reminder times, with its own weekdays and time.",
                "When there is no active Programme for today, exercises with reminders for today can appear in Home's Today's Plan. Reminder notifications are separate from the Training Schedule."
            ]
        ),
        HelpTopic(
            id: "session",
            title: "During a workout",
            summary: "Log each set, rest between sets, and end safely if you need to stop.",
            steps: [
                "Tap Complete Set after finishing the set. During rest, you can pause or resume the timer.",
                "If set logging is shown, review or adjust the reps and weight before confirming.",
                "End Workout and the close/back controls ask you to confirm. Confirming saves recorded progress; an empty routine session is discarded."
            ]
        ),
        HelpTopic(
            id: "set-logging-rpe",
            title: "Sets, reps, Miss, and RPE",
            summary: "A quick guide to the numbers shown in workout details and how to log them accurately.",
            steps: [
                "A set is one round of an exercise. Reps are the repetitions you completed in that set. Total Sets adds up the sets you actually logged; if you do an extra set, it can be higher than the planned total.",
                "During the rest prompt, use the plus and minus controls to record the reps you really completed. For weighted exercises, adjust the weight too. Then tap Log Set or Log & Finish Exercise. If rest ends first, the log stays open until you confirm it.",
                "Warm-up sets are lighter practice sets you do before your main working sets to prepare for the exercise. Set the number in the exercise editor; the first number of sets in each workout are tagged as warm-ups. They stay visible in History, but are excluded from personal best and volume stats, and are not marked as misses. You can change a set's Warm-up status when logging or editing it.",
                "Miss means a working set ended below its planned rep target. It is just a comparison with the plan, not a failure. Warm-up sets are not marked as misses.",
                "RPE means Rate of Perceived Exertion: how hard that set felt to you. On this 1–10 scale, 1 is very easy and 10 is your maximum effort. Rate the effort of that set, not the whole workout.",
                "RPE is optional. Logging it can help you remember how demanding a set felt when you review History and compare sessions. Leaving it blank is fine; it appears as a dash. LoggedIn stores RPE for your record but does not use it to automatically change your plan."
            ]
        ),
        HelpTopic(
            id: "quick-win",
            title: "Quick Win",
            summary: "A short guided movement break for days when a full workout does not fit.",
            steps: [
                "Start Quick Win from its card on Home and follow the timed movements to the end.",
                "Finishing records the activity for your streak and in History. It does not create exercise set, rep, or volume records.",
                "If you leave before finishing, the streak activity is not recorded."
            ]
        ),
        HelpTopic(
            id: "progress",
            title: "Progress, History, and export",
            summary: "Review consistency, workout records, and exercise trends in Progress.",
            steps: [
                "Progress → Overview shows your streak, consistency, milestones, activity, and other summaries.",
                "History lists saved sessions. Tap a session for details; swipe a session to delete it, with an Undo option.",
                "To correct a saved set, open Progress → History, tap the workout, then tap the pencil beside that set. Use the plus/minus controls to change reps, choose an RPE from 1–10, or tap Clear to remove its RPE. Tap Save Changes. You can also adjust weight and whether the set is marked Warm-up.",
                "Exercises shows progress for tracked movements. Use the share button on Overview or You → Data → Export History to share a CSV file."
            ]
        ),
        HelpTopic(
            id: "metrics",
            title: "Body Metrics",
            summary: "Track body weight entries separately from workout performance.",
            steps: [
                "Open You → Body Metrics to add and review your entries.",
                "Body Metrics are optional and are not required to create routines or log bodyweight workouts."
            ]
        ),
        HelpTopic(
            id: "devices",
            title: "Widgets, Apple Watch, and Siri",
            summary: "Use supported Apple features to see or control parts of a workout outside the main app.",
            steps: [
                "Add a LoggedIn widget from the iPhone or Lock Screen widget gallery for at-a-glance activity.",
                "If the Watch app is installed and connected, workout controls and rest state can sync with Apple Watch.",
                "Siri workout commands are available when configured. You can also manage notification tone in You → Reminders."
            ]
        )
    ]

    private var filteredTopics: [HelpTopic] {
        guard !searchText.isEmpty else { return topics }
        return topics.filter { $0.searchableText.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        ZStack {
            Color.setflowBg.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    introCard

                    if filteredTopics.isEmpty {
                        ContentUnavailableView.search(text: searchText)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 28)
                    } else {
                        ForEach(filteredTopics) { topic in
                            topicRow(topic)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 16)
            }
        }
        .navigationTitle("Help")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $searchText, prompt: "Search how to use LoggedIn")
    }

    private var introCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Start small. Build your rhythm.", systemImage: "door.left.hand.open")
                .font(.headline)
                .foregroundColor(.primary)
            Text("Find quick answers and practical steps for using LoggedIn. Open any topic to see more.")
                .font(.subheadline)
                .foregroundColor(.primary.opacity(0.58))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .setflowCard()
    }

    private func topicRow(_ topic: HelpTopic) -> some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array(topic.steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(index + 1)")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.setflowAccent)
                            .frame(width: 22, height: 22)
                            .background(Color.setflowAccent.opacity(0.12), in: Circle())
                        Text(step)
                            .font(.subheadline)
                            .foregroundColor(.primary.opacity(0.72))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(.top, 12)
            .padding(.bottom, 6)
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(topic.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.primary)
                Text(topic.summary)
                    .font(.caption)
                    .foregroundColor(.primary.opacity(0.52))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 4)
        }
        .tint(.setflowAccent)
        .padding(16)
        .setflowCard()
    }
}
