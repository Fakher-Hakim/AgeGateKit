/// What to do with the age range the system shares.
public enum AgeGatePolicy: Hashable, Sendable {
    /// Cover the app for people under this age.
    case block(under: MinimumAge)
    /// Request the age range and report it, but never cover the app.
    case observe
}

/// The ages the system can tell apart in every region.
public enum MinimumAge: Int, Hashable, Sendable, CaseIterable {
    case thirteen = 13
    case sixteen = 16
    case eighteen = 18
}

public enum AgeBracket: Hashable, Sendable {
    case under13
    case from13To15
    case from16To17
    case adult
    /// The system shared a range that spans several brackets.
    case undetermined
}

public enum AgeGateStatus: Hashable, Sendable {
    /// Not checked yet in this launch.
    case pending
    /// No law requires the check for this person, or the system is too old to say.
    case notRequired
    /// Answered in the last 30 days, so not asked again.
    case recentlyChecked
    case shared(AgeBracket)
    /// Under the minimum age. The app is covered.
    case blocked
    case declined
    /// The system could not answer. Asked again at the next launch.
    case unavailable
}

/// The system's answer, reduced to what the gate needs.
enum AgeSignal: Hashable, Sendable {
    case range(lower: Int?, upper: Int?)
    case declined

    /// True only when the whole range sits below `age`. The system reports "under 13" with an upper bound of 12 or 13.
    func isUnder(_ age: MinimumAge) -> Bool {
        guard case .range(let lower, let upper?) = self else { return false }
        return upper <= age.rawValue && (lower ?? 0) < age.rawValue
    }

    var status: AgeGateStatus {
        switch self {
        case .declined: .declined
        case .range(nil, nil): .unavailable
        case .range(let lower, let upper): .shared(Self.bracket(lower: lower ?? 0, upper: upper))
        }
    }

    private static func bracket(lower: Int, upper: Int?) -> AgeBracket {
        if lower >= 18 { return .adult }
        guard let upper else { return .undetermined }
        if upper <= 13, lower < 13 { return .under13 }
        if lower >= 13, upper <= 16, lower < 16 { return .from13To15 }
        if lower >= 16, upper <= 18 { return .from16To17 }
        return .undetermined
    }
}
