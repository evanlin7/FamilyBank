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
    .init(idiom: "ipad", size: "76x76", scale: "1x"),
    .init(idiom: "ipad", size: "76x76", scale: "2x"),
    .init(idiom: "ipad", size: "83.5x83.5", scale: "2x"),
]

func drawBase1024() -> NSImage {
    let size = NSSize(width: 1024, height: 1024)
    let image = NSImage(size: size)
    image.lockFocus()
    defer { image.unlockFocus() }

    // Background rounded rectangle with warm family-friendly gradient
    let bgRect = NSRect(x: 0, y: 0, width: 1024, height: 1024)
    let corner: CGFloat = 220
    let path = NSBezierPath(roundedRect: bgRect, xRadius: corner, yRadius: corner)
    let gradient = NSGradient(colors: [
        NSColor(calibratedRed: 0.95, green: 0.55, blue: 0.15, alpha: 1.0), // Warm orange
        NSColor(calibratedRed: 0.98, green: 0.75, blue: 0.25, alpha: 1.0)  // Golden yellow
    ])!
    gradient.draw(in: path, angle: 135)

    // House shape for family concept
    let houseWidth: CGFloat = 600
    let houseHeight: CGFloat = 480
    let houseX = (1024 - houseWidth) / 2
    let houseY = (1024 - houseHeight) / 2 + 40
    
    // House base (rectangular body)
    let houseBaseRect = NSRect(x: houseX, y: houseY, width: houseWidth, height: houseHeight * 0.75)
    let houseBasePath = NSBezierPath(roundedRect: houseBaseRect, xRadius: 40, yRadius: 40)
    NSColor.white.setFill()
    houseBasePath.fill()
    
    // House roof (triangle)
    let roofPath = NSBezierPath()
    roofPath.move(to: NSPoint(x: houseX - 40, y: houseBaseRect.maxY - 20))
    roofPath.line(to: NSPoint(x: houseX + houseWidth/2, y: houseBaseRect.maxY + 120))
    roofPath.line(to: NSPoint(x: houseX + houseWidth + 40, y: houseBaseRect.maxY - 20))
    roofPath.close()
    NSColor(calibratedRed: 0.2, green: 0.4, blue: 0.8, alpha: 1.0).setFill() // Blue roof
    roofPath.fill()
    
    // Door (representing bank entrance)
    let doorWidth: CGFloat = 80
    let doorHeight: CGFloat = 140
    let doorRect = NSRect(x: houseX + houseWidth/2 - doorWidth/2, y: houseY + 20, width: doorWidth, height: doorHeight)
    let doorPath = NSBezierPath(roundedRect: doorRect, xRadius: 8, yRadius: 8)
    NSColor(calibratedRed: 0.15, green: 0.3, blue: 0.6, alpha: 1.0).setFill()
    doorPath.fill()
    
    // Door handle
    let handleRect = NSRect(x: doorRect.maxX - 20, y: doorRect.midY - 6, width: 12, height: 12)
    let handlePath = NSBezierPath(ovalIn: handleRect)
    NSColor(calibratedRed: 0.9, green: 0.75, blue: 0.3, alpha: 1.0).setFill()
    handlePath.fill()
    
    // Windows (two windows for family members)
    let windowSize: CGFloat = 90
    let windowY = houseBaseRect.midY + 30
    
    // Left window
    let leftWindowRect = NSRect(x: houseX + 100, y: windowY, width: windowSize, height: windowSize)
    let leftWindowPath = NSBezierPath(roundedRect: leftWindowRect, xRadius: 8, yRadius: 8)
    NSColor(calibratedRed: 0.85, green: 0.95, blue: 1.0, alpha: 1.0).setFill()
    leftWindowPath.fill()
    
    // Right window
    let rightWindowRect = NSRect(x: houseX + houseWidth - 100 - windowSize, y: windowY, width: windowSize, height: windowSize)
    let rightWindowPath = NSBezierPath(roundedRect: rightWindowRect, xRadius: 8, yRadius: 8)
    NSColor(calibratedRed: 0.85, green: 0.95, blue: 1.0, alpha: 1.0).setFill()
    rightWindowPath.fill()
    
    // Window frames
    NSColor(calibratedRed: 0.3, green: 0.3, blue: 0.3, alpha: 1.0).setStroke()
    leftWindowPath.lineWidth = 3
    rightWindowPath.lineWidth = 3
    leftWindowPath.stroke()
    rightWindowPath.stroke()
    
    // Central coin with ¥ symbol (representing money/banking)
    let coinSize: CGFloat = 160
    let coinRect = NSRect(x: houseX + houseWidth/2 - coinSize/2, y: houseY - 100, width: coinSize, height: coinSize)
    let coinPath = NSBezierPath(ovalIn: coinRect)
    NSColor(calibratedRed: 1.0, green: 0.85, blue: 0.3, alpha: 1.0).setFill() // Golden coin
    coinPath.fill()
    
    // Coin border
    NSColor(calibratedRed: 0.9, green: 0.7, blue: 0.2, alpha: 1.0).setStroke()
    coinPath.lineWidth = 6
    coinPath.stroke()
    
    // ¥ symbol in the coin
    let yen = "¥" as NSString
    let paragraph = NSMutableParagraphStyle()
    paragraph.alignment = .center
    let yenAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 100, weight: .bold),
        .foregroundColor: NSColor(calibratedRed: 0.8, green: 0.5, blue: 0.1, alpha: 1.0),
        .paragraphStyle: paragraph
    ]
    let yenRect = NSRect(x: coinRect.minX, y: coinRect.minY + 20, width: coinRect.width, height: coinRect.height)
    yen.draw(in: yenRect, withAttributes: yenAttrs)
    
    // Family figures (simplified stick figures) in windows
    drawFamilyFigure(in: leftWindowRect, color: NSColor(calibratedRed: 0.2, green: 0.6, blue: 0.9, alpha: 1.0))
    drawFamilyFigure(in: rightWindowRect, color: NSColor(calibratedRed: 0.9, green: 0.4, blue: 0.6, alpha: 1.0))
    
    // Subtle shine effect
    let shinePath = NSBezierPath(roundedRect: NSRect(x: 100, y: 800, width: 824, height: 120), xRadius: 60, yRadius: 60)
    NSColor(calibratedWhite: 1, alpha: 0.15).setFill()
    shinePath.fill()

    return image
}

// Helper function to draw simple family figures
func drawFamilyFigure(in rect: NSRect, color: NSColor) {
    let centerX = rect.midX
    let centerY = rect.midY
    
    // Head
    let headSize: CGFloat = 20
    let headRect = NSRect(x: centerX - headSize/2, y: centerY + 10, width: headSize, height: headSize)
    let headPath = NSBezierPath(ovalIn: headRect)
    color.setFill()
    headPath.fill()
    
    // Body (simple line)
    let bodyPath = NSBezierPath()
    bodyPath.move(to: NSPoint(x: centerX, y: centerY + 10))
    bodyPath.line(to: NSPoint(x: centerX, y: centerY - 15))
    color.setStroke()
    bodyPath.lineWidth = 4
    bodyPath.stroke()
    
    // Arms
    let armPath = NSBezierPath()
    armPath.move(to: NSPoint(x: centerX - 10, y: centerY))
    armPath.line(to: NSPoint(x: centerX + 10, y: centerY))
    armPath.lineWidth = 3
    armPath.stroke()
}

func resize(image: NSImage, toPixels: Int) -> NSImage {
    let size = NSSize(width: toPixels, height: toPixels)
    let newImage = NSImage(size: size)
    
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: toPixels,
        pixelsHigh: toPixels,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: NSColorSpaceName.deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    
    let ctx = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = ctx
    
    image.draw(in: NSRect(origin: .zero, size: size), from: .zero, operation: .copy, fraction: 1.0)
    
    NSGraphicsContext.restoreGraphicsState()
    
    let result = NSImage(size: size)
    result.addRepresentation(rep)
    return result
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
let base1024 = resize(image: base, toPixels: 1024)
try? savePNG(base1024, to: iconSetURL.appendingPathComponent("AppIcon-1024.png"))

// Write all renditions
var imagesArray: [[String: Any]] = []

for spec in specs {
    let comps = spec.size.split(separator: "x")
    guard comps.count == 2 else { continue }
    
    let baseSize = String(comps[0])
    let basePtDouble = Double(baseSize) ?? 0
    let scaleInt = Int(spec.scale.replacingOccurrences(of: "x", with: "")) ?? 1
    
    // 修复：正确计算像素尺寸
    let px = Int(basePtDouble * Double(scaleInt))
    
    let filename = "AppIcon-\(baseSize)x\(baseSize)@\(scaleInt)x.png"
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


