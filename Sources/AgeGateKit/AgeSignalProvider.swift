import Foundation

#if canImport(DeclaredAgeRange)
    @preconcurrency import DeclaredAgeRange
#endif
#if canImport(UIKit)
    import UIKit
    public typealias AgeGateWindow = UIWindow
#elseif canImport(AppKit)
    import AppKit
    public typealias AgeGateWindow = NSWindow
#endif

@MainActor
protocol AgeSignalProvider {
    /// Whether a law requires the check for this person. The range is never requested otherwise.
    func isRequired() async throws -> Bool
    func request(in window: AgeGateWindow?) async throws -> AgeSignal
}

struct AgeSignalUnavailable: Error {}

/// Apple's Declared Age Range API.
struct SystemAgeSignalProvider: AgeSignalProvider {
    func isRequired() async throws -> Bool {
        #if canImport(DeclaredAgeRange)
            if #available(iOS 26.4, macOS 26.4, *) {
                return try await AgeRangeService.shared.requiredRegulatoryFeatures.contains(.declaredAgeRangeRequired)
            }
            if #available(iOS 26.2, macOS 26.2, *) {
                return try await AgeRangeService.shared.isEligibleForAgeFeatures
            }
        #endif
        return false
    }

    func request(in window: AgeGateWindow?) async throws -> AgeSignal {
        #if canImport(DeclaredAgeRange)
            if #available(iOS 26.2, macOS 26.2, *) {
                guard let window else { throw AgeSignalUnavailable() }
                #if canImport(UIKit)
                    guard var anchor = window.rootViewController else { throw AgeSignalUnavailable() }
                    while let presented = anchor.presentedViewController, !presented.isBeingDismissed {
                        anchor = presented
                    }
                #else
                    let anchor = window
                #endif
                let response = try await AgeRangeService.shared.requestAgeRange(ageGates: 13, 16, 18, in: anchor)
                switch response {
                case .sharing(let range): return .range(lower: range.lowerBound, upper: range.upperBound)
                case .declinedSharing: return .declined
                @unknown default: throw AgeSignalUnavailable()
                }
            }
        #endif
        throw AgeSignalUnavailable()
    }
}

/// Debug builds only: the launch argument `-AgeGateSimulate <case>` replaces the system's answer.
/// `-AgeGateSimulateDelay <seconds>` holds it back, to cover an app that is already in use.
enum AgeGateSimulation: String, CaseIterable {
    case under13, teen, adult, declined, error, notRequired

    static var current: AgeGateSimulation? {
        #if DEBUG
            UserDefaults.standard.string(forKey: "AgeGateSimulate").flatMap(AgeGateSimulation.init)
        #else
            nil
        #endif
    }
}

struct SimulatedAgeSignalProvider: AgeSignalProvider {
    let answer: AgeGateSimulation

    func isRequired() async throws -> Bool { answer != .notRequired }

    func request(in window: AgeGateWindow?) async throws -> AgeSignal {
        try await Task.sleep(for: .seconds(UserDefaults.standard.double(forKey: "AgeGateSimulateDelay")))
        return switch answer {
        case .under13: .range(lower: nil, upper: 12)
        case .teen: .range(lower: 13, upper: 15)
        case .adult: .range(lower: 18, upper: nil)
        case .declined: .declined
        case .error, .notRequired: throw AgeSignalUnavailable()
        }
    }
}
