import Foundation
import Combine
import WatchConnectivity

// iPhone → Apple Watch session mirroring over WatchConnectivity.
//
// This file is compiled into BOTH the iPhone and Watch targets.
//
// Why not an App Group: an App Group container is only shared between apps on
// the SAME device. The iPhone and the Watch are separate devices, so state
// written to a group container on the phone never reaches the Watch.
// WatchConnectivity is the supported channel between them.
//
// The phone sends a snapshot only when something meaningful changes. During a
// rest it sends the END TIME of the rest rather than a countdown each second;
// the Watch counts down locally from that, so the countdown stays smooth and
// the radio isn't used once a second.

nonisolated struct WatchSessionState: Codable {
    var isActive: Bool
    var routineName: String
    var exerciseName: String
    var currentSet: Int
    var totalSets: Int
    var isResting: Bool
    var isPaused: Bool
    /// Seconds remaining at the moment this snapshot was sent. Used as-is while paused.
    var restCountdown: Int
    /// When the running rest ends. nil when paused or not resting.
    var restEndsAt: Date?
    var totalRestSeconds: Int
    var exerciseIndex: Int
    var totalExercises: Int
    var updatedAt: Date

    static func inactive() -> WatchSessionState {
        WatchSessionState(
            isActive: false, routineName: "", exerciseName: "",
            currentSet: 0, totalSets: 0,
            isResting: false, isPaused: false,
            restCountdown: 0, restEndsAt: nil, totalRestSeconds: 0,
            exerciseIndex: 0, totalExercises: 0,
            updatedAt: Date()
        )
    }
}

nonisolated final class WatchConnectivityManager: NSObject, ObservableObject, WCSessionDelegate, @unchecked Sendable {

    static let shared = WatchConnectivityManager()

    /// Watch side: the latest session state received from the iPhone.
    @Published private(set) var state: WatchSessionState?

    private static let payloadKey = "watchSessionState"
    private var lastSent: WatchSessionState?   // iPhone side; touched from the main thread only

    private override init() { super.init() }

    /// Call once at launch on both the iPhone and the Watch.
    func activate() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    // MARK: - iPhone → Watch

    #if os(iOS)

    /// Sends a snapshot if it differs meaningfully from the last one sent.
    /// Safe to call every second from the rest timer — unchanged ticks are dropped.
    func send(_ newState: WatchSessionState) {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated,
              session.isPaired,
              session.isWatchAppInstalled
        else { return }

        if let last = lastSent, !Self.isMeaningfullyDifferent(newState, from: last) { return }
        guard let data = try? JSONEncoder().encode(newState) else { return }
        let payload: [String: Any] = [Self.payloadKey: data]

        // applicationContext keeps only the latest value and is delivered even
        // if the Watch app isn't running yet. If it throws we leave lastSent
        // alone so the next event retries.
        do { try session.updateApplicationContext(payload) } catch { return }
        lastSent = newState

        // Immediate delivery when the Watch app is in the foreground.
        if session.isReachable {
            session.sendMessage(payload, replyHandler: nil, errorHandler: nil)
        }
    }

    /// Tells the Watch there is no live session any more.
    func clearSession() { send(.inactive()) }

    /// While a rest is counting down the Watch tracks it itself, so ticks are
    /// not worth sending — only a changed end time (rest extended or skipped) is.
    private static func isMeaningfullyDifferent(_ a: WatchSessionState, from b: WatchSessionState) -> Bool {
        if a.isActive != b.isActive || a.routineName != b.routineName
            || a.exerciseName != b.exerciseName || a.currentSet != b.currentSet
            || a.totalSets != b.totalSets || a.isResting != b.isResting
            || a.isPaused != b.isPaused || a.totalRestSeconds != b.totalRestSeconds
            || a.exerciseIndex != b.exerciseIndex || a.totalExercises != b.totalExercises {
            return true
        }
        switch (a.restEndsAt, b.restEndsAt) {
        case let (x?, y?): return abs(x.timeIntervalSince(y)) > 1.5
        case (nil, nil):   return false
        default:           return true
        }
    }

    #endif

    // MARK: - Receiving (Watch)

    private func handle(_ payload: [String: Any]) {
        guard let data = payload[Self.payloadKey] as? Data,
              let incoming = try? JSONDecoder().decode(WatchSessionState.self, from: data)
        else { return }

        DispatchQueue.main.async { [self] in
            // A queued context can land after a newer message; never go backwards.
            if let current = state, incoming.updatedAt < current.updatedAt { return }
            state = incoming
        }
    }

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession,
                 activationDidCompleteWith activationState: WCSessionActivationState,
                 error: Error?) {
        guard activationState == .activated else { return }
        #if os(watchOS)
        // The Watch app may launch after the phone already sent state.
        handle(session.receivedApplicationContext)
        #elseif os(iOS)
        // A fresh launch has no live session. If a previous run was killed
        // mid-session, don't leave the Watch showing a stale one.
        DispatchQueue.main.async { [self] in
            if lastSent == nil { send(.inactive()) }
        }
        #endif
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        handle(applicationContext)
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        handle(message)
    }

    #if os(iOS)
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) { session.activate() }
    #endif
}
