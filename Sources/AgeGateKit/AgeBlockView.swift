import SwiftUI

/// The dialog: information only, with no button and no way to dismiss it.
struct AgeBlockView: View {
    let text: AgeGateText
    let style: AgeGateStyle
    let layoutDirection: LayoutDirection

    var body: some View {
        ZStack {
            style.background.ignoresSafeArea()
            // why: the card scrolls only when it does not fit, at large text sizes or in landscape.
            ViewThatFits(in: .vertical) {
                card
                ScrollView { card.padding(.vertical, 16) }
            }
            .padding(.horizontal, 24)
        }
        .environment(\.layoutDirection, layoutDirection)
        .preferredColorScheme(style.colorScheme)
    }

    private var card: some View {
        VStack(spacing: 16) {
            Image(systemName: style.symbol)
                .font(.largeTitle)
                .foregroundStyle(style.accent)
                .accessibilityHidden(true)
            Text(text.title)
                .font(style.titleFont)
                .foregroundStyle(style.title)
                .accessibilityAddTraits(.isHeader)
            Text(text.message)
                .font(style.messageFont)
                .foregroundStyle(style.message)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(28)
        .frame(maxWidth: 440)
        .background(style.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .accessibilityElement(children: .contain)
    }
}
