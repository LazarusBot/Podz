import SwiftUI

/// Lenny's drawing (Figma "Lenny's pick", Nov 2026): a soft, slightly uneven
/// squircle head (100 x 90.54) with two slanted pill eyes low on its right, and,
/// for his pick, a ring of the same shape around it (140 x 127). Each shape is
/// drawn in its own Figma box and fitted, centred, into whatever rect it gets
/// (so a square frame shows the head centred, a little shorter than wide).
enum LennyGeometry {
    static let headSize = CGSize(width: 100, height: 90.5381)
    static let ringSize = CGSize(width: 140, height: 127)

    /// Maps a point of a `box`-sized drawing into `rect`, fitted and centred.
    static func mapper(_ box: CGSize, in rect: CGRect) -> (CGFloat, CGFloat) -> CGPoint {
        let scale = min(rect.width / box.width, rect.height / box.height)
        let x0 = rect.midX - box.width * scale / 2
        let y0 = rect.midY - box.height * scale / 2
        return { x, y in CGPoint(x: x0 + x * scale, y: y0 + y * scale) }
    }

    /// The middle of the eyes in a square frame (for blinks and grow-ins).
    static let eyeCenter = UnitPoint(x: 0.752, y: 0.655)
}

/// The head's outline (no eyes).
struct LennyHeadShape: Shape {
    func path(in rect: CGRect) -> Path {
        let pt = LennyGeometry.mapper(LennyGeometry.headSize, in: rect)
        var p = Path()
        p.move(to: pt(50.2539, 0.0))
        p.addCurve(to: pt(100.0, 40.792), control1: pt(77.7279, 0.0), control2: pt(100.0, 1.98991))
        p.addCurve(to: pt(50.2539, 90.5381), control1: pt(100.0, 88.548), control2: pt(77.7279, 90.5381))
        p.addCurve(to: pt(0.507812, 40.792), control1: pt(22.78, 90.5381), control2: pt(-4.0453, 82.3296))
        p.addCurve(to: pt(50.2539, 0.0), control1: pt(4.46164, 4.72607), control2: pt(22.7801, 3.25789e-05))
        p.closeSubpath()
        return p
    }
}

/// The two eyes, in the head's box: fill them to draw them, or use them as holes.
struct LennyEyesShape: Shape {
    func path(in rect: CGRect) -> Path {
        let pt = LennyGeometry.mapper(LennyGeometry.headSize, in: rect)
        var p = Path()
        p.move(to: pt(70.0, 48.0))
        p.addCurve(to: pt(62.6436, 55.3438), control1: pt(66.8506, 47.4616), control2: pt(63.636, 49.5387))
        p.addLine(to: pt(61.0752, 64.5166))
        p.addCurve(to: pt(65.5, 73.5), control1: pt(60.0828, 70.3214), control2: pt(62.3508, 72.9614))
        p.addCurve(to: pt(72.4805, 66.4668), control1: pt(68.6493, 74.0384), control2: pt(71.488, 72.2715))
        p.addLine(to: pt(74.0488, 57.293))
        p.addCurve(to: pt(70.0, 48.0), control1: pt(75.0412, 51.488), control2: pt(73.1494, 48.5384))
        p.closeSubpath()
        p.move(to: pt(86.0, 47.999))
        p.addCurve(to: pt(80.4287, 52.7627), control1: pt(83.5156, 47.5744), control2: pt(81.178, 48.3797))
        p.addLine(to: pt(78.9209, 61.5811))
        p.addCurve(to: pt(82.0, 68.5), control1: pt(78.1716, 65.9641), control2: pt(79.5156, 68.0751))
        p.addCurve(to: pt(87.9189, 63.1191), control1: pt(84.4846, 68.9248), control2: pt(87.1696, 67.5024))
        p.addLine(to: pt(89.4268, 54.3008))
        p.addCurve(to: pt(86.0, 47.999), control1: pt(90.1761, 49.9176), control2: pt(88.4846, 48.4238))
        p.closeSubpath()
        return p
    }
}

/// The ring around the head in his pick (its outline; stroke it inside).
struct LennyRingShape: Shape {
    func path(in rect: CGRect) -> Path {
        let pt = LennyGeometry.mapper(LennyGeometry.ringSize, in: rect)
        var p = Path()
        p.move(to: pt(140.0, 57.2199))
        p.addCurve(to: pt(70.3556, 127.0), control1: pt(140.0, 124.209), control2: pt(108.819, 127.0))
        p.addCurve(to: pt(0.711095, 57.2199), control1: pt(31.892, 127.0), control2: pt(-5.66334, 115.486))
        p.addCurve(to: pt(70.3558, 0.0), control1: pt(6.24647, 6.62911), control2: pt(31.8922, 0.0))
        p.addCurve(to: pt(140.0, 57.2199), control1: pt(108.819, 0.0), control2: pt(140.0, 2.7912))
        p.closeSubpath()
        return p
    }
}
