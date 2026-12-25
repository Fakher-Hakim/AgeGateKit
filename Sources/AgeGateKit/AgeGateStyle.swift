import SwiftUI

/// The look of the dialog. Every value has a system default.
public struct AgeGateStyle {
    public var accent: Color
    public var background: Color
    public var card: Color
    public var title: Color
    public var message: Color
    public var titleFont: Font
    public var messageFont: Font
    public var symbol: String
    /// Set it when the app forces light or dark mode.
    public var colorScheme: ColorScheme?

    public init(
        accent: Color = .accentColor,
        background: Color = AgeGateStyle.systemBackground,
        card: Color = AgeGateStyle.systemCard,
        title: Color = .primary,
        message: Color = .secondary,
        titleFont: Font = .title2.bold(),
        messageFont: Font = .body,
        symbol: String = "hand.raised.fill",
        colorScheme: ColorScheme? = nil
    ) {
        self.accent = accent
        self.background = background
        self.card = card
        self.title = title
        self.message = message
        self.titleFont = titleFont
        self.messageFont = messageFont
        self.symbol = symbol
        self.colorScheme = colorScheme
    }

    #if canImport(UIKit)
        public static var systemBackground: Color { Color(uiColor: .systemGroupedBackground) }
        public static var systemCard: Color { Color(uiColor: .secondarySystemGroupedBackground) }
    #else
        public static var systemBackground: Color { Color(nsColor: .windowBackgroundColor) }
        public static var systemCard: Color { Color(nsColor: .controlBackgroundColor) }
    #endif
}

/// The words of the dialog.
public struct AgeGateText: Hashable, Sendable {
    public var title: String
    public var message: String

    public init(title: String, message: String) {
        self.title = title
        self.message = message
    }

    /// The built-in text, in the closest language to `locale`.
    /// - Parameters:
    ///   - appName: the app's display name when nil.
    ///   - locale: the language the app is running in when nil.
    public static func standard(for age: MinimumAge, appName: String? = nil, locale: Locale? = nil) -> AgeGateText {
        let language = AgeGateStrings.language(for: locale)
        let entry = AgeGateStrings.table[language] ?? AgeGateStrings.english
        let info = Bundle.main
        let name =
            appName ?? info.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
            ?? info.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "this app"
        let message = entry.message
            .replacingOccurrences(of: "{age}", with: String(age.rawValue))
            .replacingOccurrences(of: "{app}", with: name)
        return AgeGateText(title: entry.title, message: message)
    }
}
