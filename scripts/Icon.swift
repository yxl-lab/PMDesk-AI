import SwiftUI

@main
struct Icon {
    @MainActor static func main() throws {
        _ = NSApplication.shared
        let folder = URL(fileURLWithPath: CommandLine.arguments[1])
        for size in [16, 32, 128, 256, 512] {
            for scale in [1, 2] {
                let side = CGFloat(size * scale)
                let mark = BrandMark().frame(width: side * 0.81, height: side * 0.81)
                    .shadow(color: .black.opacity(0.22), radius: side * 0.021, y: side * 0.02).frame(
                        width: side, height: side)
                let renderer = ImageRenderer(content: mark)
                guard let cg = renderer.cgImage else { fatalError("No icon") }
                let name = "icon_\(size)x\(size)" + (scale == 2 ? "@2x" : "") + ".png"
                try NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:])!.write(
                    to: folder.appending(path: name))
            }
        }
    }
}
