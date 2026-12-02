import SwiftUI

/// Lenny's drawing (Figma "Lenny", Dec 2026): **a soft, cat-eared splat** with
/// two slanted pill eyes. One drawing, two cuts of it:
///
/// - **the whole character** (`LennyFigureShape` + `LennyFigureEyesShape`): ears,
///   face and the puddle he stands in, fitted into its own tight box. For big
///   Lenny (the first sight, a pose, the app icon).
/// - **the circle-cropped head** (`LennyCropBodyShape` + `LennyCropEyesShape`):
///   the same drawing seen through a 200 x 200 box whose circle is the avatar:
///   the head fills a round frame, the character is knocked out of the disc and
///   his eyes are the disc's color again. For every small place he speaks
///   (avatar, the search button).
///
/// The points are the Figma's own (the 200 x 200 avatar frame); each cut is
/// fitted, centred, into whatever rect it gets (so a square frame shows the
/// whole character centred, a bit shorter than wide).
enum LennyGeometry {
    /// The avatar's frame (its circle is inscribed in it).
    static let cropBox = CGRect(x: 0, y: 0, width: 200, height: 200)
    /// The whole character's tight box, in the same coordinates.
    static let figureBox = CGRect(x: -14.5212, y: 24.2212, width: 247.2172, height: 222.3830)

    /// Maps a point of a drawing in `box` into `rect`, fitted and centred.
    static func mapper(_ box: CGRect, in rect: CGRect) -> (CGFloat, CGFloat) -> CGPoint {
        let scale = min(rect.width / box.width, rect.height / box.height)
        let x0 = rect.midX - box.width * scale / 2 - box.minX * scale
        let y0 = rect.midY - box.height * scale / 2 - box.minY * scale
        return { x, y in CGPoint(x: x0 + x * scale, y: y0 + y * scale) }
    }

    /// The middle of the eyes in a square frame (for blinks and grow-ins), for
    /// the whole character and for the cropped head.
    static let figureEyeCenter = UnitPoint(x: 0.6431, y: 0.4245)
    static let cropEyeCenter = UnitPoint(x: 0.7223, y: 0.5837)
    /// Where the whole character's feet are in a square frame, for squashes.
    static let figureBase = UnitPoint(x: 0.5, y: 0.9498)
}

/// The drawing itself, in the 200 x 200 avatar coordinates.
private enum LennyPaths {
    static func body(_ pt: (CGFloat, CGFloat) -> CGPoint) -> Path {
        var p = Path()
        p.move(to: pt(142.58, 24.2972))
        p.addCurve(to: pt(178.298, 74.7447), control1: pt(157.315, 26.8165), control2: pt(168.629, 77.3845))
        p.addCurve(to: pt(211.631, 93.747), control1: pt(194.001, 70.4574), control2: pt(216.657, 64.3486))
        p.addCurve(to: pt(162.189, 159.566), control1: pt(209.729, 104.871), control2: pt(174.134, 142.405))
        p.addCurve(to: pt(211.631, 224.904), control1: pt(150.244, 176.728), control2: pt(282.748, 162.032))
        p.addCurve(to: pt(124.825, 197.521), control1: pt(140.515, 287.775), control2: pt(150.494, 193.684))
        p.addCurve(to: pt(34.9301, 233.146), control1: pt(99.1544, 201.358), control2: pt(173.333, 256.808))
        p.addCurve(to: pt(72.0889, 155.803), control1: pt(-103.472, 209.484), control2: pt(94.8528, 166.88))
        p.addCurve(to: pt(37.3578, 56.1924), control1: pt(49.3245, 144.725), control2: pt(23.3708, 111.37))
        p.addCurve(to: pt(98.4288, 66.6332), control1: pt(44.2639, 28.948), control2: pt(70.7153, 64.7211))
        p.addCurve(to: pt(142.58, 24.2972), control1: pt(113.549, 65.7637), control2: pt(130.054, 22.1557))
        p.closeSubpath()
        return p
    }

    static func eyes(_ pt: (CGFloat, CGFloat) -> CGPoint) -> Path {
        var p = Path()
        p.move(to: pt(136.859, 94.2822))
        p.addCurve(to: pt(125.613, 108.562), control1: pt(132.135, 93.4745), control2: pt(127.099, 99.8681))
        p.addLine(to: pt(123.264, 122.3))
        p.addCurve(to: pt(129.128, 139.504), control1: pt(121.778, 130.994), control2: pt(124.404, 138.696))
        p.addCurve(to: pt(140.373, 125.225), control1: pt(133.852, 140.311), control2: pt(138.886, 133.918))
        p.addLine(to: pt(142.721, 111.487))
        p.addCurve(to: pt(136.859, 94.2822), control1: pt(144.208, 102.793), control2: pt(141.583, 95.0902))
        p.closeSubpath()
        p.move(to: pt(161.07, 93.971))
        p.addCurve(to: pt(152.289, 104.703), control1: pt(157.343, 93.3338), control2: pt(153.412, 98.139))
        p.addLine(to: pt(150.032, 117.91))
        p.addCurve(to: pt(154.748, 130.95), control1: pt(148.909, 124.475), control2: pt(151.021, 130.313))
        p.addCurve(to: pt(163.528, 120.218), control1: pt(158.475, 131.587), control2: pt(162.406, 126.782))
        p.addLine(to: pt(165.786, 107.011))
        p.addCurve(to: pt(161.07, 93.971), control1: pt(166.908, 100.446), control2: pt(164.797, 94.6082))
        p.closeSubpath()
        return p
    }
}

// MARK: - The whole character

/// The whole character's outline (no eyes).
struct LennyFigureShape: Shape {
    func path(in rect: CGRect) -> Path {
        LennyPaths.body(LennyGeometry.mapper(LennyGeometry.figureBox, in: rect))
    }
}

/// The two eyes, in the whole character's box: fill them to draw them, or use
/// them as holes.
struct LennyFigureEyesShape: Shape {
    func path(in rect: CGRect) -> Path {
        LennyPaths.eyes(LennyGeometry.mapper(LennyGeometry.figureBox, in: rect))
    }
}

// MARK: - The circle-cropped head

/// The character as seen through the avatar's circle (outline, no eyes). It
/// runs well outside the circle: it is meant to be knocked out of a disc.
struct LennyCropBodyShape: Shape {
    func path(in rect: CGRect) -> Path {
        LennyPaths.body(LennyGeometry.mapper(LennyGeometry.cropBox, in: rect))
    }
}

/// The two eyes, in the cropped head's box.
struct LennyCropEyesShape: Shape {
    func path(in rect: CGRect) -> Path {
        LennyPaths.eyes(LennyGeometry.mapper(LennyGeometry.cropBox, in: rect))
    }
}

/// The cropped head's face in one piece, the eyes as holes of the character
/// (fill it with the even-odd rule): for a static face cut out of a bar.
struct LennyCropFaceShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = LennyCropBodyShape().path(in: rect)
        p.addPath(LennyCropEyesShape().path(in: rect))
        return p
    }
}
