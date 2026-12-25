import Foundation
import Observation

/// Requests the age range where a law requires it, and remembers whether the app is covered.
@MainActor
@Observable
public final class AgeGate {
    public static let shared: AgeGate = {
        let store = AgeGateStore.standard
        guard let answer = AgeGateSimulation.current else {
            return AgeGate(provider: SystemAgeSignalProvider(), store: store)
        }
        // why: every simulated launch must ask, whatever the last one answered.
        store.lastAnswer = nil
        return AgeGate(provider: SimulatedAgeSignalProvider(answer: answer), store: store)
    }()

    /// Safe to read at any time, including before the first window: use it to hold back analytics and other SDKs.
    public nonisolated static var isBlocked: Bool { AgeGateStore.standard.isBlocked }

    public private(set) var status: AgeGateStatus = .pending
    public private(set) var isBlocked: Bool
    /// The app was covered at launch or at any time since.
    @ObservationIgnored private(set) var hasBeenBlocked: Bool

    @ObservationIgnored private let provider: any AgeSignalProvider
    @ObservationIgnored private let store: AgeGateStore
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private var isChecking = false

    /// How long an answer or a refusal lasts before the system is asked again.
    static let answerLifetime: TimeInterval = 30 * 24 * 60 * 60

    init(provider: any AgeSignalProvider, store: AgeGateStore, now: @escaping () -> Date = Date.init) {
        self.provider = provider
        self.store = store
        self.now = now
        isBlocked = store.isBlocked
        hasBeenBlocked = store.isBlocked
    }

    /// Waits for this launch's first check, so prompts and SDKs can start after it. Returns early after `timeout`,
    /// so a slow system never holds the app back. Needs a view with `.ageGate` on screen.
    public func waitForCheck(timeout: Duration = .seconds(10)) async {
        let clock = ContinuousClock()
        let deadline = clock.now + timeout
        while status == .pending, clock.now < deadline, !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(30))
        }
    }

    /// `window` is where the system shows its own sharing prompt.
    func check(_ policy: AgeGatePolicy, in window: @MainActor () -> AgeGateWindow?) async {
        guard !isChecking else { return }
        isChecking = true
        defer { isChecking = false }

        if policy == .observe { setBlocked(false) }
        // why: a covered app is always checked again, so it opens as soon as the age is corrected.
        if !isBlocked, let last = store.lastAnswer, (0..<Self.answerLifetime).contains(now().timeIntervalSince(last)) {
            status = .recentlyChecked
            return
        }
        do {
            guard try await provider.isRequired() else {
                setBlocked(false)
                status = .notRequired
                return
            }
            let signal = try await provider.request(in: window())
            apply(signal, policy: policy)
        } catch {
            status = isBlocked ? .blocked : .unavailable
        }
    }

    private func apply(_ signal: AgeSignal, policy: AgeGatePolicy) {
        let answer = signal.status
        if answer != .unavailable { store.lastAnswer = now() }
        if case .shared = answer, case .block(let age) = policy {
            setBlocked(signal.isUnder(age))
        }
        status = isBlocked ? .blocked : answer
    }

    private func setBlocked(_ blocked: Bool) {
        if blocked { hasBeenBlocked = true }
        if store.isBlocked != blocked { store.isBlocked = blocked }
        if isBlocked != blocked { isBlocked = blocked }
    }
}
