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
    static let sprig = tone(0x284de7, 0x5373fb)
    static let leaf = tone(0x2445cf, 0x99b7ff)
    static let paper = tone(0xffffff, 0x1c1f28)
    static let mist = tone(0xf6f8fe, 0x171922)
    static let rail = tone(0xf4f7fd, 0x20232f)
    static let hairline = tone(0xdfe5f1, 0x393f4f)
    static let ink = tone(0x141f40, 0xf1f4fc)
    static let dim = tone(0x57647d, 0xaab6ce)
    static let activeRail = tone(0xdfe8ff, 0x303d63)
    static let amber = tone(0xa14d16, 0xffb980)
    static let violet = tone(0x7254b5, 0xcabaff)
}

enum PlanstrandIdentity {
    static func name(_ zh: Bool) -> String { zh ? "主线" : "Planstrand" }
    static func category(_ zh: Bool) -> String { zh ? "产品经理工作台" : "Workspace for Product Managers" }
    static func title(_ zh: Bool) -> String { name(zh) + " · " + category(zh) }

    private static func image(_ filename: String) -> NSImage {
        let folder: URL
        if Bundle.main.bundleURL.pathExtension == "app", let resources = Bundle.main.resourceURL {
            folder = resources.appending(path: "Artwork")
        } else {
            #if SWIFT_PACKAGE
                folder = Bundle.module.resourceURL!.appending(path: "Artwork")
            #else
                // Standalone render and test tools run from the checkout.
                folder = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
                    .appending(path: "Sources/Roadsprig/Artwork")
            #endif
        }
        return NSImage(contentsOf: folder.appending(path: filename))
            ?? NSImage(systemSymbolName: "link", accessibilityDescription: nil)!
    }
    static let icon = image("PlanstrandIcon.png")
    static let ribbon = image("Strand.jpg")
}

struct SprigMark: View {
    var body: some View {
        Image(nsImage: PlanstrandIdentity.icon)
            .resizable().interpolation(.high).aspectRatio(1, contentMode: .fit)
            .accessibilityHidden(true)
    }
}

struct BrandArtwork: View {
    var body: some View {
        GeometryReader { proxy in
            Image(nsImage: PlanstrandIdentity.ribbon)
                .resizable().interpolation(.high).scaledToFill()
                .frame(width: proxy.size.width, height: proxy.size.height, alignment: .trailing)
                .clipped()
        }.accessibilityHidden(true)
    }
}

struct PlanstrandLockup: View {
    let zh: Bool
    var compact = false
    var showIcon = true
    var body: some View {
        HStack(spacing: compact ? 8 : 10) {
            if showIcon {
                SprigMark()
                    .frame(width: compact ? 26 : 36, height: compact ? 26 : 36)
                    .shadow(color: Color.black.opacity(0.12), radius: 2, y: 1)
            }
            Text(PlanstrandIdentity.name(zh))
                .font(.system(size: compact ? 16 : (zh ? 25 : 22), weight: .bold))
                .tracking(zh ? -0.4 : -0.65).foregroundStyle(Color.ink)
            Rectangle().fill(Color.dim.opacity(0.42)).frame(width: 1, height: compact ? 12 : 18)
            Text(PlanstrandIdentity.category(zh))
                .font(.system(size: compact ? (zh ? 12 : 11.5) : (zh ? 17 : 14), weight: .medium))
                .foregroundStyle(compact ? Color.dim : Color.ink)
        }
        .lineLimit(1).minimumScaleFactor(0.86)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(PlanstrandIdentity.title(zh))
    }
}
