import Foundation
import Testing

@testable import AgeGateKit

@MainActor
private final class FakeProvider: AgeSignalProvider {
    var required: Result<Bool, AgeSignalUnavailable> = .success(true)
    var signal: Result<AgeSignal, AgeSignalUnavailable> = .success(.declined)
    private(set) var requests = 0

    func isRequired() async throws -> Bool { try required.get() }
    func request(in window: AgeGateWindow?) async throws -> AgeSignal {
        requests += 1
        return try signal.get()
    }
}

private let child = AgeSignal.range(lower: nil, upper: 12)
private let adult = AgeSignal.range(lower: 18, upper: nil)

@MainActor
@Suite struct AgeGateTests {
    private let provider = FakeProvider()
    private let store: AgeGateStore
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    init() throws {
        store = AgeGateStore(defaults: try #require(UserDefaults(suiteName: "AgeGateKitTests." + UUID().uuidString)))
    }

    private func launch(_ policy: AgeGatePolicy = .block(under: .thirteen), daysLater: Double = 0) async -> AgeGate {
        let date = start.addingTimeInterval(daysLater * 86_400)
        let gate = AgeGate(provider: provider, store: store, now: { date })
        await gate.check(policy) { nil }
        return gate
    }

    @Test func blocksUnder13() async {
        provider.signal = .success(child)
        let gate = await launch()
        #expect(gate.isBlocked && gate.status == .blocked && store.isBlocked)
    }

    @Test func observeNeverBlocks() async {
        provider.signal = .success(child)
        let gate = await launch(.observe)
        #expect(!gate.isBlocked && !store.isBlocked && gate.status == .shared(.under13))
    }

    @Test(arguments: [
        (AgeSignal.range(lower: 13, upper: 15), AgeBracket.from13To15),
        (.range(lower: 13, upper: 16), .from13To15),
        (.range(lower: 16, upper: 17), .from16To17),
        (.range(lower: 18, upper: nil), .adult),
        (.range(lower: nil, upper: 17), .undetermined),
    ])
    func allows13AndOlder(signal: AgeSignal, bracket: AgeBracket) async {
        provider.signal = .success(signal)
        let gate = await launch()
        #expect(!gate.isBlocked && gate.status == .shared(bracket))
    }

    @Test func neverRequestsWhenNotRequired() async {
        provider.required = .success(false)
        let gate = await launch()
        #expect(provider.requests == 0 && gate.status == .notRequired)
    }

    @Test func missingBoundsAreUnknownAndAskedAgain() async {
        provider.signal = .success(.range(lower: nil, upper: nil))
        let gate = await launch()
        #expect(!gate.isBlocked && gate.status == .unavailable)
        _ = await launch()
        #expect(provider.requests == 2)
    }

    @Test func errorsStayOpenAndAreAskedAgain() async {
        provider.signal = .failure(AgeSignalUnavailable())
        #expect(await launch().status == .unavailable)
        provider.signal = .success(child)
        #expect(await launch().isBlocked)
    }

    @Test func refusalStaysOpenFor30Days() async {
        #expect(await launch().status == .declined)
        #expect(await launch(daysLater: 29).status == .recentlyChecked)
        #expect(provider.requests == 1)
        _ = await launch(daysLater: 31)
        #expect(provider.requests == 2)
    }

    @Test func aClockSetBackAsksAgain() async {
        _ = await launch()
        _ = await launch(daysLater: -5)
        #expect(provider.requests == 2)
    }

    @Test func blockSurvivesErrorsAndRefusals() async {
        provider.signal = .success(child)
        _ = await launch()
        #expect(AgeGate(provider: provider, store: store).isBlocked)
        provider.signal = .success(.declined)
        #expect(await launch().status == .blocked)
        provider.required = .failure(AgeSignalUnavailable())
        #expect(await launch().status == .blocked)
    }

    @Test func blockLiftsWhenOldEnoughOrNotRequired() async {
        provider.signal = .success(child)
        _ = await launch()
        provider.signal = .success(adult)
        #expect(await !launch().isBlocked)
        provider.signal = .success(child)
        _ = await launch(daysLater: 31)
        #expect(store.isBlocked)
        provider.required = .success(false)
        #expect(await !launch(daysLater: 31).isBlocked)
        #expect(!store.isBlocked)
    }

    @Test func minimumAgeFollowsThePolicy() {
        #expect(AgeSignal.range(lower: 13, upper: 15).isUnder(.sixteen))
        #expect(AgeSignal.range(lower: 16, upper: 17).isUnder(.eighteen))
        #expect(!AgeSignal.range(lower: 16, upper: 17).isUnder(.sixteen))
        #expect(!AgeSignal.range(lower: 13, upper: 13).isUnder(.thirteen))
    }

    @Test func waitForCheckTimesOut() async {
        let gate = AgeGate(provider: provider, store: store)
        await gate.waitForCheck(timeout: .milliseconds(60))
        #expect(gate.status == .pending)
    }
}

@Suite struct AgeGateStringsTests {
    @Test(arguments: AgeGateStrings.table.keys.sorted())
    func everyLanguageIsComplete(language: String) throws {
        let entry = try #require(AgeGateStrings.table[language])
        #expect(!entry.title.isEmpty)
        #expect(entry.message.components(separatedBy: "\n\n").filter { !$0.isEmpty }.count == 3)
        #expect(entry.message.contains("{app}") && entry.message.contains("{age}"))
        #expect(AgeGateStrings.language(for: Locale(identifier: language)) == language)
        let text = AgeGateText.standard(for: .thirteen, appName: "Example", locale: Locale(identifier: language))
        #expect(text.message.contains("Example") && text.message.contains("13") && !text.message.contains("{"))
    }

    @Test(arguments: [
        ("es-CO", "es-419"), ("es-MX", "es-419"), ("pt", "pt-BR"), ("zh", "zh-Hans"), ("zh-TW", "zh-Hant"),
        ("fr-CA", "fr"), ("nb-NO", "nb"), ("sw", "en"),
    ])
    func closestLanguage(wanted: String, found: String) {
        #expect(AgeGateStrings.language(for: Locale(identifier: wanted)) == found)
    }

    @Test func rightToLeft() {
        #expect(AgeGateStrings.isRightToLeft(Locale(identifier: "ar")))
        #expect(AgeGateStrings.isRightToLeft(Locale(identifier: "ur")))
        #expect(!AgeGateStrings.isRightToLeft(Locale(identifier: "en")))
    }
}
