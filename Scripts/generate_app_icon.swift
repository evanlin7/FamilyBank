import Foundation
import AppKit

struct IconSpec {
    let idiom: String
    let size: String // e.g. "20x20"
    let scale: String // e.g. "2x"
}

let specs: [IconSpec] = [
    // iPhone
    .init(idiom: "iphone", size: "20x20", scale: "2x"),
    .init(idiom: "iphone", size: "20x20", scale: "3x"),
    .init(idiom: "iphone", size: "29x29", scale: "2x"),
    .init(idiom: "iphone", size: "29x29", scale: "3x"),
    .init(idiom: "iphone", size: "40x40", scale: "2x"),
    .init(idiom: "iphone", size: "40x40", scale: "3x"),
    .init(idiom: "iphone", size: "60x60", scale: "2x"),
    .init(idiom: "iphone", size: "60x60", scale: "3x"),
    // iPad
    .init(idiom: "ipad", size: "20x20", scale: "1x"),
    .init(idiom: "ipad", size: "20x20", scale: "2x"),
    .init(idiom: "ipad", size: "29x29", scale: "1x"),
    .init(idiom: "ipad", size: "29x29", scale: "2x"),
    .init(idiom: "ipad", size: "40x40", scale: "1x"),
    .init(idiom: "ipad", size: "40x40", scale: "2x"),
    .init(idiom: "ipad", size: "76x76", scale: "2x"),
    .init(idiom: "ipad", size: "83.5x83.5", scale: "2x"),
]

func drawBase1024() -> NSImage {
    let size = NSSize(width: 1024, height: 1024)
    let image = NSImage(size: size)
    image.lockFocus()
    defer { image.unlockFocus() }

    // Background rounded rectangle with gradient
    let bgRect = NSRect(x: 0, y: 0, width: 1024, height: 1024)
    let corner: CGFloat = 220
    let path = NSBezierPath(roundedRect: bgRect, xRadius: corner, yRadius: corner)
    let gradient = NSGradient(colors: [
        NSColor(calibratedRed: 0.11, green: 0.44, blue: 0.99, alpha: 1.0),
        NSColor(calibratedRed: 0.09, green: 0.78, blue: 0.98, alpha: 1.0)
    ])!
    gradient.draw(in: path, angle: 90)

    // Wallet body (white rounded rect)
    let walletWidth: CGFloat = 720
    let walletHeight: CGFloat = 460
    let walletRect = NSRect(x: (1024-walletWidth)/2, y: (1024-walletHeight)/2, width: walletWidth, height: walletHeight)
    let walletPath = NSBezierPath(roundedRect: walletRect, xRadius: 80, yRadius: 80)
    NSColor.white.setFill()
    walletPath.fill()

    // Button dot on wallet
    let dotRect = NSRect(x: walletRect.maxX - 70, y: walletRect.midY - 22, width: 44, height: 44)
    let dotPath = NSBezierPath(ovalIn: dotRect)
    NSColor(calibratedWhite: 0.9, alpha: 1).setFill()
    dotPath.fill()

    // Coin with ¥ on the left
    let coinRect = NSRect(x: walletRect.minX + 40, y: walletRect.midY - 120, width: 240, height: 240)
    let coinPath = NSBezierPath(ovalIn: coinRect)
    NSColor(calibratedRed: 0.94, green: 0.97, blue: 1.0, alpha: 1.0).setFill()
    coinPath.fill()

    let yen = "¥" as NSString
    let paragraph = NSMutableParagraphStyle()
    paragraph.alignment = .center
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 160, weight: .heavy),
        .foregroundColor: NSColor(calibratedRed: 0.16, green: 0.50, blue: 0.98, alpha: 1.0),
        .paragraphStyle: paragraph
    ]
    let textRect = NSRect(x: coinRect.minX, y: coinRect.minY + 22, width: coinRect.width, height: coinRect.height)
    yen.draw(in: textRect, withAttributes: attrs)

    // Subtle shine at top
    let shinePath = NSBezierPath(roundedRect: NSRect(x: 80, y: 780, width: 864, height: 140), xRadius: 70, yRadius: 70)
    NSColor(calibratedWhite: 1, alpha: 0.12).setFill()
    shinePath.fill()

    return image
}

func resize(image: NSImage, toPixels: Int) -> NSImage {
    let size = NSSize(width: toPixels, height: toPixels)
    let newImage = NSImage(size: size)
    newImage.lockFocus()
    image.draw(in: NSRect(origin: .zero, size: size), from: .zero, operation: .copy, fraction: 1.0)
    newImage.unlockFocus()
    return newImage
}

func savePNG(_ image: NSImage, to url: URL) throws {
    guard let tiff = image.tiffRepresentation,
          let rep = NSBitmapImageRep(data: tiff),
          let png = rep.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "icon", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to encode PNG"])
    }
    try png.write(to: url)
}

let fm = FileManager.default
let projectRoot = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let iconSetURL = projectRoot
    .appendingPathComponent("Resources/Assets.xcassets/AppIcon.appiconset", isDirectory: true)

let base = drawBase1024()
try? savePNG(base, to: iconSetURL.appendingPathComponent("AppIcon-1024.png"))

// Write all renditions
var imagesArray: [[String: Any]] = []

for spec in specs {
    let comps = spec.size.split(separator: "x")
    guard comps.count == 2, let basePt = Int(comps[0]) else { continue }
    let scaleInt = Int(spec.scale.replacingOccurrences(of: "x", with: "")) ?? 1
    let px = basePt * scaleInt
    let filename = "AppIcon-\(basePt)x\(basePt)@\(scaleInt)x.png"
    let resized = resize(image: base, toPixels: px)
    try? savePNG(resized, to: iconSetURL.appendingPathComponent(filename))
    imagesArray.append([
        "idiom": spec.idiom,
        "size": spec.size,
        "scale": spec.scale,
        "filename": filename
    ])
}

// Marketing 1024
imagesArray.append([
    "idiom": "ios-marketing",
    "size": "1024x1024",
    "scale": "1x",
    "filename": "AppIcon-1024.png"
])

let contents: [String: Any] = [
    "images": imagesArray,
    "info": ["author": "generator", "version": 1]
]

let jsonURL = iconSetURL.appendingPathComponent("Contents.json")
let data = try JSONSerialization.data(withJSONObject: contents, options: [.prettyPrinted, .sortedKeys])
try data.write(to: jsonURL)

print("Generated app icons at: \(iconSetURL.path)")


