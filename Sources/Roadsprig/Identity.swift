import SwiftUI

extension Color {
    static func tone(_ day: Int, _ night: Int) -> Color {
        Color(
            nsColor: NSColor(name: nil) { appearance in
                let value = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? night : day
                return NSColor(
                    srgbRed: CGFloat(value >> 16) / 255, green: CGFloat(value >> 8 & 255) / 255,
                    blue: CGFloat(value & 255) / 255, alpha: 1)
            })
    }
    static let sprig = tone(0x097966, 0x18927e)
    static let leaf = tone(0x096b59, 0x64d6b2)
    static let paper = tone(0xffffff, 0x242628)
    static let mist = tone(0xf5f7f6, 0x1b1d1f)
    static let rail = tone(0xf1f4f3, 0x202223)
    static let hairline = tone(0xe2e7e5, 0x383c3e)
    static let ink = tone(0x1c2927, 0xeff4f3)
    static let dim = tone(0x64706d, 0xa4adaa)
    static let activeRail = tone(0xd9ebe5, 0x23423d)
    static let amber = tone(0xb75a20, 0xffb477)
    static let violet = tone(0x7759b4, 0xbca4ee)
}

struct SprigMark: View {
    var body: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / 100, y: size.height / 100)
            let field = Path(
                roundedRect: CGRect(x: 0, y: 0, width: 100, height: 100), cornerRadius: 23, style: .continuous)
            context.fill(
                field,
                with: .linearGradient(
                    Gradient(colors: [
                        Color(red: 0.09, green: 0.65, blue: 0.53), Color(red: 0.016, green: 0.29, blue: 0.27),
                    ]), startPoint: .zero, endPoint: CGPoint(x: 78, y: 100)))
            var stem = Path()
            stem.move(to: CGPoint(x: 26, y: 75))
            stem.addLine(to: CGPoint(x: 62, y: 39))
            stem.move(to: CGPoint(x: 43, y: 58))
            stem.addLine(to: CGPoint(x: 43, y: 44))
            stem.addCurve(to: CGPoint(x: 27, y: 28), control1: CGPoint(x: 43, y: 32), control2: CGPoint(x: 38, y: 28))
            stem.move(to: CGPoint(x: 44, y: 57))
            stem.addLine(to: CGPoint(x: 58, y: 57))
            stem.addCurve(to: CGPoint(x: 74, y: 73), control1: CGPoint(x: 69, y: 57), control2: CGPoint(x: 74, y: 63))
            context.stroke(
                stem, with: .color(.white), style: StrokeStyle(lineWidth: 8, lineCap: .round, lineJoin: .round))
            for point in [(26, 75), (27, 28), (74, 73)] {
                context.fill(
                    Path(ellipseIn: CGRect(x: point.0 - 7, y: point.1 - 7, width: 14, height: 14)), with: .color(.white)
                )
            }
            var leaf = Path()
            leaf.move(to: CGPoint(x: 54, y: 46))
            leaf.addCurve(to: CGPoint(x: 81, y: 19), control1: CGPoint(x: 52, y: 27), control2: CGPoint(x: 65, y: 19))
            leaf.addCurve(to: CGPoint(x: 54, y: 46), control1: CGPoint(x: 81, y: 37), control2: CGPoint(x: 73, y: 48))
            context.fill(
                leaf,
                with: .linearGradient(
                    Gradient(colors: [
                        Color(red: 0.74, green: 0.94, blue: 0.38), Color(red: 0.96, green: 1, blue: 0.68),
                    ]), startPoint: CGPoint(x: 54, y: 46), endPoint: CGPoint(x: 81, y: 19)))
        }.aspectRatio(1, contentMode: .fit).accessibilityHidden(true)
    }
}
