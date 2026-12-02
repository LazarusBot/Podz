import SwiftUI

/// Lenny's speech bubble (Figma "Lenny", Dec 2026): **a slanted, sharp-cornered
/// parallelogram with a small tail at its lower left**. The right edge leans
/// forward, the left edge runs down into the tail. Drawn in the rect it gets
/// (the tail included: it drops `tail` below the body), the slant is a fixed
/// size so a tall, multi-line bubble keeps the same lean.
struct LennyBubbleShape: Shape {
    /// How far the right edge leans (top further right than bottom).
    static let slant: CGFloat = 26
    /// How far the tail drops below the body.
    static let tail: CGFloat = 8
    /// Where the body's top-left corner and bottom-left corner sit from the tail.
    private static let topLeft: CGFloat = 22
    private static let bottomLeft: CGFloat = 16

    func path(in rect: CGRect) -> Path {
        let bodyBottom = rect.maxY - Self.tail
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + Self.topLeft, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - Self.slant, y: bodyBottom))
        p.addLine(to: CGPoint(x: rect.minX + Self.bottomLeft, y: bodyBottom))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

extension View {
    /// Puts the view in Lenny's slanted bubble: `fill` is the bubble's color
    /// (the text inside is the caller's, in the ground color). The padding keeps
    /// the content inside the slant and above the tail.
    ///
    /// No minimum-height frame: it capped a multi-line bubble at one line. The
    /// padding alone gives a one-line bubble its 40 (and the tail below).
    func lennyBubble(fill: Color) -> some View {
        self
            .padding(.leading, 38)
            .padding(.trailing, 30)
            .padding(.vertical, 11)
            .padding(.bottom, LennyBubbleShape.tail)
            .background(LennyBubbleShape().fill(fill))
    }
}
