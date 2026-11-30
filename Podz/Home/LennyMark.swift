import SwiftUI

/// How Lenny is doing, told by its face.
enum LennyMood: Equatable {
    /// Searching: a slow sway.
    case working
    /// Found something: a happy hop.
    case happy
    /// Couldn't: a shake of the head, "no".
    case sorry
    /// Nothing to say: the face just rests.
    case idle
}

/// Lenny's face (two eyes, drawn at the size of his disc: size it like the disc) with its moves. Size and color are
/// the caller's; the mood only moves it. Moves play once when the mood
/// changes; with Reduce Motion it stays still.
struct LennyMark: View {
    let mood: LennyMood
    /// Off when the whole head carries the moves (`LennyDisc`): the eyes then
    /// only hold the error pose. On where only the eyes are drawn (a bar).
    var movesEyes = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Move {
        var rotation = 0.0
        /// As a fraction of the face's height, so a hop is the same hop on a
        /// 26 pt avatar and on the intro's big disc.
        var lift = 0.0
        var scale = 1.0
    }

    /// How he looks once he couldn't find anything (the Figma "Error" frame): the
    /// eyes leant 11.4° to the right and sunk a little (5.3% of the disc down,
    /// 1.7% right). It is a resting pose, not a move, so it holds on a bubble
    /// that is sorry from its first frame too.
    private var isSorry: Bool { mood == .sorry }

    var body: some View {
        LennyEyesShape()
            .phaseAnimator(mood == .working && movesEyes && !reduceMotion ? [-9.0, 9.0] : [0.0]) { view, angle in
                view.rotationEffect(.degrees(angle))
            } animation: { _ in .easeInOut(duration: 0.7) }
            .keyframeAnimator(initialValue: Move(), trigger: reduceMotion ? .working : mood) { view, move in
                view
                    .rotationEffect(.degrees(move.rotation))
                    .visualEffect { content, proxy in
                        content.offset(y: move.lift * proxy.size.height)
                    }
                    .scaleEffect(move.scale)
            } keyframes: { _ in
                // The same tracks for every mood; a mood that doesn't use a
                // move just keeps its values at rest.
                let shake = mood == .sorry && movesEyes ? 1.0 : 0.0
                let hop = mood == .happy && movesEyes ? 1.0 : 0.0
                // A shake of the head, settling.
                KeyframeTrack(\.rotation) {
                    LinearKeyframe(-16 * shake, duration: 0.11)
                    LinearKeyframe(14 * shake, duration: 0.14)
                    LinearKeyframe(-11 * shake, duration: 0.14)
                    LinearKeyframe(8 * shake, duration: 0.12)
                    LinearKeyframe(-4 * shake, duration: 0.1)
                    SpringKeyframe(0, duration: 0.2)
                }
                // A light hop when happy (the eyes stay well inside the disc:
                // 8.5% of its height up, a swell of 8%).
                KeyframeTrack(\.lift) {
                    SpringKeyframe(-0.085 * hop, duration: 0.22)
                    SpringKeyframe(0, duration: 0.5, spring: .bouncy)
                }
                KeyframeTrack(\.scale) {
                    SpringKeyframe(1 + 0.08 * hop, duration: 0.22)
                    SpringKeyframe(1, duration: 0.5, spring: .bouncy)
                }
            }
            // The error pose, on top of whatever move is playing.
            .rotationEffect(.degrees(isSorry ? 11.4 : 0))
            .visualEffect { content, proxy in
                content.offset(x: isSorry ? proxy.size.width * 0.017 : 0, y: isSorry ? proxy.size.height * 0.053 : 0)
            }
            .animation(.smooth(duration: 0.3), value: isSorry)
    }
}

/// Lenny's disc with his eyes **cut out of it**: they are holes, so they show
/// whatever is behind the disc (the ground in light or dark, a photo, a
/// bubble), never a color painted on. Size it like the disc. `color` is the
/// disc's; the eye parameters are for his intro (they come in, they blink).
struct LennyDisc: View {
    var mood: LennyMood = .idle
    var color: Color = .homeText
    /// 0...1: the eyes growing in from nothing.
    var eyesScale: CGFloat = 1
    /// 1 = open; a blink squashes it (never to a line).
    var eyesHeight: CGFloat = 1
    var eyesOpacity: Double = 1
    /// A slow breath at rest (for a big Lenny on his own, like the intro).
    var breathes = false
    /// Where the eyes look, as a fraction of his size (0 = straight ahead).
    var eyesOffset: CGSize = .zero

    private let eyeCenter = LennyGeometry.eyeCenter

    var body: some View {
        LennyHeadShape()
            .fill(color)
            .mask {
                ZStack {
                    Rectangle()
                    LennyMark(mood: mood, movesEyes: false)
                        .visualEffect { content, proxy in
                            content.offset(x: eyesOffset.width * proxy.size.width, y: eyesOffset.height * proxy.size.height)
                        }
                        .scaleEffect(x: 1, y: eyesHeight, anchor: eyeCenter)
                        .scaleEffect(eyesScale, anchor: eyeCenter)
                        .opacity(eyesOpacity)
                        .foregroundColor(.black)
                        .blendMode(.destinationOut)
                }
                .compositingGroup()
            }
            // The moods move the whole head, not only the eyes.
            .modifier(LennyBodyMotion(mood: mood, breathes: breathes))
    }
}

/// How Lenny's whole head moves with his mood, from its base like a body:
/// **happy** = a hop with squash and stretch (a crouch, a stretched jump about
/// a fifth of his height, a squashed landing, a settle); **sorry** = a shake of
/// the head that settles into a slight slump; **working** = a slow sway from
/// the base; **idle** = still, or a slow breath when `breathes`. Played once per
/// mood change (the sway and the breath loop). Reduce Motion: none of it.
private struct LennyBodyMotion: ViewModifier {
    let mood: LennyMood
    let breathes: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Move {
        var rotation = 0.0
        /// A fraction of his height (negative is up).
        var lift = 0.0
        var scaleX = 1.0
        var scaleY = 1.0
    }

    func body(content: Content) -> some View {
        content
            // Working: a slow sway from the base.
            .phaseAnimator(mood == .working && !reduceMotion ? [-5.0, 5.0] : [0.0]) { view, angle in
                view.rotationEffect(.degrees(angle), anchor: .bottom)
            } animation: { _ in .easeInOut(duration: 0.8) }
            // Idle on his own: a slow breath.
            .phaseAnimator(breathes && mood == .idle && !reduceMotion ? [1.0, 1.025] : [1.0]) { view, breath in
                view.scaleEffect(x: 1, y: breath, anchor: .bottom)
            } animation: { _ in .easeInOut(duration: 1.6) }
            .keyframeAnimator(initialValue: Move(), trigger: reduceMotion ? .idle : mood) { view, move in
                view
                    .scaleEffect(x: move.scaleX, y: move.scaleY, anchor: .bottom)
                    .rotationEffect(.degrees(move.rotation), anchor: .bottom)
                    .visualEffect { content, proxy in
                        content.offset(y: move.lift * proxy.size.height)
                    }
            } keyframes: { _ in
                let hop = mood == .happy ? 1.0 : 0.0
                let shake = mood == .sorry ? 1.0 : 0.0
                // Hop: crouch, stretch up, land squashed, settle.
                KeyframeTrack(\.scaleY) {
                    SpringKeyframe(1 - 0.1 * hop - 0.04 * shake, duration: 0.12)
                    SpringKeyframe(1 + 0.08 * hop, duration: 0.18)
                    SpringKeyframe(1 - 0.07 * hop, duration: 0.14)
                    SpringKeyframe(1, duration: 0.4, spring: .bouncy)
                }
                KeyframeTrack(\.scaleX) {
                    SpringKeyframe(1 + 0.08 * hop, duration: 0.12)
                    SpringKeyframe(1 - 0.05 * hop, duration: 0.18)
                    SpringKeyframe(1 + 0.06 * hop, duration: 0.14)
                    SpringKeyframe(1, duration: 0.4, spring: .bouncy)
                }
                KeyframeTrack(\.lift) {
                    LinearKeyframe(0, duration: 0.12)
                    SpringKeyframe(-0.2 * hop, duration: 0.2)
                    SpringKeyframe(0, duration: 0.16)
                    LinearKeyframe(0, duration: 0.3)
                }
                // Sorry: a shake of the whole head from its base, settling.
                KeyframeTrack(\.rotation) {
                    LinearKeyframe(-8 * shake, duration: 0.11)
                    LinearKeyframe(7 * shake, duration: 0.14)
                    LinearKeyframe(-5 * shake, duration: 0.14)
                    LinearKeyframe(3 * shake, duration: 0.12)
                    SpringKeyframe(0, duration: 0.25)
                }
            }
            // Sorry, at rest: a slight slump.
            .scaleEffect(x: 1, y: mood == .sorry ? 0.96 : 1, anchor: .bottom)
            .animation(.smooth(duration: 0.3), value: mood == .sorry)
    }
}
