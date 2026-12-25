import SwiftUI

extension View {
    /// Requests the age range where a law requires it. Put it on the root view of every window.
    /// - Parameters:
    ///   - policy: cover the app under an age, or only observe.
    ///   - style: the look of the dialog.
    ///   - text: your own words, or nil for the built-in text.
    ///   - appName: the name in the built-in text; the app's display name when nil.
    ///   - locale: the language of the built-in text; the app's language when nil.
    ///   - onChange: called with each new status. Do not send it to analytics.
    public func ageGate(
        _ policy: AgeGatePolicy,
        style: AgeGateStyle = AgeGateStyle(),
        text: AgeGateText? = nil,
        appName: String? = nil,
        locale: Locale? = nil,
        onChange: @escaping @MainActor (AgeGateStatus) -> Void = { _ in }
    ) -> some View {
        modifier(
            AgeGateModifier(
                policy: policy, style: style, text: text, appName: appName, locale: locale, onChange: onChange))
    }
}

extension View {
    /// Starts the app only when it is not covered. Use it next to `.ageGate`, in place of a startup `.task`.
    /// - Parameters:
    ///   - allowed: called when the first check ends and the app is open, and again if a block lifts.
    ///     Its argument is true when the app was covered before: turn data collection back on.
    ///   - blocked: called when the app is covered: turn data collection off.
    public func onAgeGate(
        allowed: @escaping @MainActor (_ wasBlocked: Bool) -> Void,
        blocked: @escaping @MainActor () -> Void
    ) -> some View {
        task(id: AgeGate.shared.isBlocked) {
            let gate = AgeGate.shared
            if gate.isBlocked { return blocked() }
            await gate.waitForCheck()
            guard !Task.isCancelled, !gate.isBlocked else { return }
            allowed(gate.hasBeenBlocked)
        }
    }
}

private struct AgeGateModifier: ViewModifier {
    let policy: AgeGatePolicy
    let style: AgeGateStyle
    let text: AgeGateText?
    let appName: String?
    let locale: Locale?
    let onChange: @MainActor (AgeGateStatus) -> Void

    @Environment(\.scenePhase) private var scenePhase
    @State private var host = AgeGateHost()
    @State private var needsCheck = true
    private var gate: AgeGate { .shared }

    private var minimumAge: MinimumAge? {
        if case .block(let age) = policy { age } else { nil }
    }

    private var dialog: AgeBlockView? {
        guard gate.isBlocked, let minimumAge else { return nil }
        return AgeBlockView(
            text: text ?? .standard(for: minimumAge, appName: appName, locale: locale), style: style,
            layoutDirection: AgeGateStrings.isRightToLeft(locale) ? .rightToLeft : .leftToRight)
    }

    func body(content: Content) -> some View {
        covered(content)
            .background(WindowReader(host: host).accessibilityHidden(true))
            .task(id: Trigger(isActive: scenePhase == .active, hasWindow: host.window != nil)) {
                guard scenePhase == .active, host.window != nil, needsCheck else { return }
                needsCheck = false
                // why: not a child of this task, which is cancelled when the system's own prompt makes the scene
                // inactive.
                Task { await gate.check(policy) { host.promptWindow } }
            }
            .onChange(of: scenePhase) { _, phase in
                // why: a parent may have corrected the age in Settings and come back.
                if phase == .background, gate.isBlocked { needsCheck = true }
            }
            .onChange(of: gate.status) { _, status in onChange(status) }
    }

    #if canImport(UIKit)
        private func covered(_ content: Content) -> some View {
            content
                .onChange(of: gate.isBlocked, initial: true) { host.show(dialog) }
                .onChange(of: host.window == nil) { host.show(dialog) }
        }
    #else
        @ViewBuilder private func covered(_ content: Content) -> some View {
            if let dialog { dialog } else { content }
        }
    #endif

    private struct Trigger: Hashable {
        let isActive: Bool
        let hasWindow: Bool
    }
}

/// Knows the window the app is in and, on iOS, keeps the dialog in its own window above sheets and alerts.
@MainActor
@Observable
final class AgeGateHost {
    fileprivate(set) var window: AgeGateWindow?

    #if canImport(UIKit)
        @ObservationIgnored private var cover: UIWindow?

        var promptWindow: UIWindow? { cover ?? window }

        func show(_ dialog: AgeBlockView?) {
            guard let dialog else {
                guard let cover else { return }
                cover.isHidden = true
                self.cover = nil
                window?.makeKey()
                return
            }
            guard cover == nil, let window, let scene = window.windowScene else { return }
            window.endEditing(true)
            let controller = UIHostingController(rootView: dialog)
            controller.view.accessibilityViewIsModal = true
            let cover = UIWindow(windowScene: scene)
            cover.windowLevel = .alert + 1
            cover.rootViewController = controller
            cover.makeKeyAndVisible()
            self.cover = cover
        }
    #else
        var promptWindow: NSWindow? { window }
    #endif
}

#if canImport(UIKit)
    private struct WindowReader: UIViewRepresentable {
        let host: AgeGateHost
        func makeUIView(context: Context) -> Probe { Probe(host: host) }
        func updateUIView(_ view: Probe, context: Context) {}

        final class Probe: UIView {
            private weak var host: AgeGateHost?
            init(host: AgeGateHost) {
                self.host = host
                super.init(frame: .zero)
                isUserInteractionEnabled = false
            }
            @available(*, unavailable) required init?(coder: NSCoder) { nil }
            override func didMoveToWindow() {
                super.didMoveToWindow()
                // why: SwiftUI state must not change while the view tree is being updated.
                Task { [weak self] in
                    guard let self, let window = self.window else { return }
                    host?.window = window
                }
            }
        }
    }
#else
    private struct WindowReader: NSViewRepresentable {
        let host: AgeGateHost
        func makeNSView(context: Context) -> Probe { Probe(host: host) }
        func updateNSView(_ view: Probe, context: Context) {}

        final class Probe: NSView {
            private weak var host: AgeGateHost?
            init(host: AgeGateHost) {
                self.host = host
                super.init(frame: .zero)
            }
            @available(*, unavailable) required init?(coder: NSCoder) { nil }
            override func viewDidMoveToWindow() {
                super.viewDidMoveToWindow()
                Task { [weak self] in
                    guard let self, let window = self.window else { return }
                    host?.window = window
                }
            }
        }
    }
#endif
