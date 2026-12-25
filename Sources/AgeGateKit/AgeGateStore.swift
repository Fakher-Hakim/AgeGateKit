import Foundation

/// The only data kept: whether the app is covered, and when the system last answered.
struct AgeGateStore {
    let defaults: UserDefaults
    var prefix = "AgeGateKit."

    var isBlocked: Bool {
        get { defaults.bool(forKey: prefix + "blocked") }
        nonmutating set { defaults.set(newValue, forKey: prefix + "blocked") }
    }

    var lastAnswer: Date? {
        get { defaults.object(forKey: prefix + "lastAnswer") as? Date }
        nonmutating set { defaults.set(newValue, forKey: prefix + "lastAnswer") }
    }

    static var standard: AgeGateStore {
        // why: a simulated answer must never cover the app on the next normal launch.
        AgeGateStore(
            defaults: .standard, prefix: AgeGateSimulation.current == nil ? "AgeGateKit." : "AgeGateKit.simulated.")
    }
}
