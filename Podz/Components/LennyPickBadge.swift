import SwiftUI

/// "Lenny's pick", the Figma lockup: Lenny's head inside a ring of the same
/// shape (the ground showing between them), with the verified seal (a
/// scalloped badge with a check) on the ring's lower right. Drawn in the
/// Figma's own space (ring 140 x 127, head 100 wide at 20, 17, seal 50 at
/// 95, 80) and scaled so the head is `size` wide. `homeText` ring, head and
/// seal; the eyes and the check are holes or ground, so it follows light and
/// dark.
struct LennyPickBadge: View {
    /// The head's width; the ring around it is 1.4 times that.
    var size: CGFloat = 16

    private var k: CGFloat { size / 100 }

    var body: some View {
        ZStack(alignment: .topLeading) {
            LennyRingShape()
                .stroke(Color.homeText, lineWidth: 20 * k)
                .clipShape(LennyRingShape())
                .frame(width: 140 * k, height: 127 * k)
            // LennyDisc centres the head in a square: the square's top sits
            // 4.73 above the head's.
            LennyDisc()
                .frame(width: 100 * k, height: 100 * k)
                .offset(x: 20 * k, y: (17 - 4.73) * k)
            LennySeal()
                .frame(width: 50 * k, height: 50 * k)
                .offset(x: 95 * k, y: 80 * k)
        }
        .frame(width: 145 * k, height: 130 * k, alignment: .topLeading)
        .accessibilityHidden(true)
    }
}

/// The verified seal: a scalloped badge in `homeText`, a check in
/// `homeBackground`, and a ring of the ground around it.
struct LennySeal: View {
    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            ZStack {
                ScallopShape()
                    .fill(Color.homeBackground)
                    .frame(width: side * 1.24, height: side * 1.24)
                ScallopShape()
                    .fill(Color.homeText)
                    .frame(width: side, height: side)
                CheckShape()
                    .stroke(
                        Color.homeBackground,
                        style: StrokeStyle(lineWidth: max(side * 0.09, 1), lineCap: .round, lineJoin: .round)
                    )
                    .frame(width: side, height: side)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}

/// A rounded eight-lobed badge.
private struct ScallopShape: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        var path = Path()
        let steps = 160
        for step in 0...steps {
            let angle = Double(step) / Double(steps) * 2 * .pi
            let r = radius * (0.92 + 0.08 * cos(8 * angle))
            let point = CGPoint(x: center.x + CGFloat(cos(angle)) * r, y: center.y + CGFloat(sin(angle)) * r)
            if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}

private struct CheckShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width * 0.34, y: rect.height * 0.50))
        path.addLine(to: CGPoint(x: rect.width * 0.46, y: rect.height * 0.62))
        path.addLine(to: CGPoint(x: rect.width * 0.68, y: rect.height * 0.38))
        return path
    }
}
