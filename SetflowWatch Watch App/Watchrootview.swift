import SwiftUI

struct WatchRootView: View {
    // Pushed from the iPhone over WatchConnectivity — no polling timer.
    @ObservedObject private var connectivity = WatchConnectivityManager.shared

    var body: some View {
        Group {
            if let state = connectivity.state, state.isActive {
                WatchSessionView(state: state)
            } else {
                WatchIdleView()
            }
        }
    }
}

struct WatchIdleView: View {
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "figure.strengthtraining.traditional")
                .font(.system(size: 36))
                .foregroundColor(.blue)
            Text("Setflow")
                .font(.headline)
                .foregroundColor(.white)
            Text("Start a session\non your iPhone")
                .font(.caption2)
                .foregroundColor(.white.opacity(0.5))
                .multilineTextAlignment(.center)
        }
    }
}
