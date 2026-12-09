import SwiftUI

struct WatchSessionView: View {
    let state: WatchSessionState

    /// Seconds left in the rest at `date`. While running, counts down locally
    /// from the end time the phone sent; while paused, shows the frozen value.
    private func remainingSeconds(at date: Date) -> Int {
        if state.isPaused { return state.restCountdown }
        guard let end = state.restEndsAt else { return state.restCountdown }
        return max(0, Int(end.timeIntervalSince(date).rounded(.up)))
    }

    private func restProgress(for seconds: Int) -> Double {
        guard state.totalRestSeconds > 0 else { return 0 }
        return min(1, Double(seconds) / Double(state.totalRestSeconds))
    }

    var body: some View {
        if state.isResting { restView } else { activeView }
    }

    // MARK: Active

    private var activeView: some View {
        VStack(spacing: 6) {
            // Session progress dots
            HStack(spacing: 4) {
                ForEach(0..<max(1, state.totalExercises), id: \.self) { i in
                    Circle()
                        .fill(i < state.exerciseIndex ? Color.blue :
                              i == state.exerciseIndex ? Color.white :
                              Color.white.opacity(0.2))
                        .frame(width: 6, height: 6)
                }
            }

            Spacer(minLength: 4)

            Text(state.exerciseName)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            Text("Set \(state.currentSet) of \(state.totalSets)")
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))

            Spacer(minLength: 4)

            // Set pip dots
            HStack(spacing: 6) {
                ForEach(1...max(1, state.totalSets), id: \.self) { i in
                    Circle()
                        .fill(i < state.currentSet ? Color.blue :
                              i == state.currentSet ? Color.white :
                              Color.white.opacity(0.2))
                        .frame(width: 8, height: 8)
                }
            }
        }
        .padding(.horizontal, 8)
    }

    // MARK: Resting

    private var restView: some View {
        TimelineView(.periodic(from: .now, by: 1.0)) { context in
            let seconds  = remainingSeconds(at: context.date)
            let progress = restProgress(for: seconds)

            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.12), lineWidth: 6)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.orange, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: progress)

                VStack(spacing: 2) {
                    Text("\(seconds)")
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(.orange)
                        .contentTransition(.numericText())
                        .animation(.easeInOut(duration: 0.25), value: seconds)
                    Text(state.isPaused ? "PAUSED" : "REST")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(.white.opacity(0.5))
                        .tracking(1)
                }
            }
            .padding(12)
        }
    }
}
