import SwiftUI

/// "Search a region or ask Lenny". Two modes:
///
/// - **Classic search** (tapping the bar): a plain pill field that filters
///   the cards. Nothing moves.
/// - **Lenny** (tapping the round mark; Paper "Home2" frames): the bar
///   inverts, Lenny rolls from the trailing end to the leading end and its
///   disc melts into the bar so only the eyes stay visible, and
///   the field asks for a route. Leaving the field rolls it back.
struct HomeSearchPill: View {
    /// What the field currently edits — the screen swaps this between the
    /// classic query and the Lenny route.
    @Binding var text: String
    @Binding var isLennyMode: Bool
    /// Owned by the screen, so a tap outside can drop focus from there.
    var isFocused: FocusState<Bool>.Binding
    /// Called on the keyboard's Search key.
    var onSubmit: () -> Void = {}

    /// Lenny's button is his circle-cropped head: the round button is the disc.
    private let buttonSize: CGFloat = 40
    /// The avatar disc inside the opened "Ask Lenny ?" pill (3 in from the edge).
    private let avatarSize: CGFloat = 34
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let inset: CGFloat = 9
    /// Lenny's button with its label ("Ask Lenny"): it opens up to this width
    /// while the search field has the keyboard, and is the round mark otherwise.
    private let askWidth: CGFloat = 134

    /// Searching in the plain field (not in Lenny mode): Lenny is offered.
    private var offersAsk: Bool { isFocused.wrappedValue && !isLennyMode }

    var body: some View {
        ZStack(alignment: isLennyMode ? .leading : .trailing) {
            field
            lennyMark
                .padding(inset)
        }
        .frame(height: 60)
        .background(isLennyMode ? Color.homeText : Color.homePill, in: Capsule())
        .contentShape(Capsule())
        .onTapGesture { isFocused.wrappedValue = true }
        .animation(.smooth(duration: 0.4), value: isLennyMode)
        .animation(.smooth(duration: 0.35), value: isFocused.wrappedValue)
    }

    private var field: some View {
        TextField(
            "",
            text: $text,
            prompt: T(isLennyMode ? "Chamonix to Zermatt in 5 days" : "Search a region")
                .foregroundColor(isLennyMode ? .homeSubtitleOnInverse : .homeSubtitle)
        )
        .font(AppFont.regularLabel(14))
        .foregroundColor(isLennyMode ? .homeBackground : .homeText)
        // The caret follows the tint: against the inverted bar it has to
        // be the ground color.
        .tint(isLennyMode ? .homeBackground : .homeText)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .submitLabel(.search)
        .focused(isFocused)
        .onSubmit(onSubmit)
        // Room for the mark on whichever side it's on, plus the gap.
        .padding(.leading, isLennyMode ? inset + buttonSize + 20 : 28)
        .padding(.trailing, isLennyMode ? 28 : inset + (offersAsk ? askWidth : buttonSize) + 8)
    }

    private var buttonWidth: CGFloat { offersAsk ? askWidth : buttonSize }

    /// The round button's face (at rest): the character as a hole in the disc,
    /// the eyes staying the disc's, the size of the button, clipped to its circle.
    private var faceShape: some View {
        LennyCropFaceShape()
            .fill(style: FillStyle(eoFill: true))
            .clipShape(Circle())
            .frame(width: buttonSize, height: buttonSize)
    }

    /// What is drawn on the capsule (not cut out of it): in Lenny mode the face
    /// painted in the ground color, and once the button opens into "Ask Lenny ?"
    /// (the Figma pill) **his avatar disc in the ground color, the character in
    /// the capsule's color, and the words in the ground color**.
    private var buttonPaint: some View {
        HStack(spacing: offersAsk ? 10 : 0) {
            ZStack {
                faceShape
                    .foregroundColor(.homeBackground)
                    // One full turn as it slides across: the "roll" (Reduce
                    // Motion: it only slides).
                    .rotationEffect(.degrees(isLennyMode && !reduceMotion ? 360 : 0))
                    .opacity(isLennyMode ? 1 : 0)
                LennyDisc(color: .homeBackground)
                    .frame(width: avatarSize, height: avatarSize)
                    .opacity(offersAsk ? 1 : 0)
            }
            .frame(width: offersAsk ? avatarSize : buttonSize, height: buttonSize)
            .padding(.leading, offersAsk ? (buttonSize - avatarSize) / 2 : 0)

            if offersAsk {
                T("Ask Lenny ?")
                    .font(AppFont.semiBoldLabel(13))
                    .foregroundColor(.homeBackground)
                    .lineLimit(1)
                    .fixedSize()
                    .transition(.opacity)
            }
        }
        .frame(width: buttonWidth, height: buttonSize, alignment: .leading)
    }

    /// The `homeText` capsule. At rest **Lenny's face is cut out of it** (the
    /// character a hole, the eyes left in) so the bar shows through. In Lenny
    /// mode the button melts into the bar, which is the same color, so a hole
    /// would vanish: there the face is painted in the ground color instead (what
    /// a hole through the bar would show), crossfading with the hole as the bar
    /// inverts. Opened into "Ask Lenny ?" it is the Figma pill: a ground-colored
    /// avatar disc with the character in the capsule's color, and the words.
    private var buttonCapsule: some View {
        Capsule()
            .fill(Color.homeText)
            .frame(width: buttonWidth, height: buttonSize)
            .mask {
                ZStack(alignment: .leading) {
                    Rectangle()
                    faceShape
                        .foregroundColor(.black)
                        .opacity(isLennyMode || offersAsk ? 0 : 1)
                        .blendMode(.destinationOut)
                }
                .compositingGroup()
            }
            .overlay(alignment: .leading) { buttonPaint }
            .contentShape(Capsule())
    }

    /// Lenny's button. At rest it is the round mark. When you start searching
    /// in the field it opens into "Ask Lenny" on a solid capsule, an offer
    /// at the moment you're looking for a pod. In Lenny mode it is the round
    /// mark again, rolled to the leading end and melted into the bar so only
    /// the eyes stay visible.
    private var lennyMark: some View {
        Button {
            isLennyMode.toggle()
            isFocused.wrappedValue = true
        } label: {
            buttonCapsule
        }
        .buttonStyle(TapScaleButtonStyle())
        .accessibilityLabel(tr("Ask Lenny"))
        .accessibilityHint(tr("Describe your trip and Lenny finds the huts"))
        .accessibilityAddTraits(isLennyMode ? .isSelected : [])
    }
}
