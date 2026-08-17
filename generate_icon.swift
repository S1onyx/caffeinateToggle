#!/usr/bin/env swift
import AppKit

let iconsetPath = "/tmp/AppIcon.iconset"
let icnsOutput = NSString(string: "~/Tools/CaffeinateToggle/CaffeinateToggle.app/Contents/Resources/AppIcon.icns").expandingTildeInPath

// macOS iconset: (filename, pixel size)
let sizes: [(String, Int)] = [
    ("icon_16x16",        16),
    ("icon_16x16@2x",     32),
    ("icon_32x32",        32),
    ("icon_32x32@2x",     64),
    ("icon_128x128",     128),
    ("icon_128x128@2x",  256),
    ("icon_256x256",     256),
    ("icon_256x256@2x",  512),
    ("icon_512x512",     512),
    ("icon_512x512@2x", 1024),
]

func renderIcon(size: Int) -> NSImage {
    let s = CGFloat(size)
    let image = NSImage(size: NSSize(width: s, height: s))
    image.lockFocus()

    // Rounded rect background with gradient
    let rect = NSRect(x: 0, y: 0, width: s, height: s)
    let cornerRadius = s * 0.22
    let path = NSBezierPath(roundedRect: rect, xRadius: cornerRadius, yRadius: cornerRadius)

    // Dark gradient background
    let gradient = NSGradient(
        starting: NSColor(red: 0.12, green: 0.13, blue: 0.18, alpha: 1),
        ending:   NSColor(red: 0.22, green: 0.24, blue: 0.32, alpha: 1)
    )!
    gradient.draw(in: path, angle: -45)

    // Draw SF Symbol "cup.and.saucer.fill"
    let symbolSize = s * 0.52
    let config = NSImage.SymbolConfiguration(pointSize: symbolSize, weight: .medium)
    if let symbol = NSImage(systemSymbolName: "cup.and.saucer.fill", accessibilityDescription: nil)?
        .withSymbolConfiguration(config) {

        let symSize = symbol.size
        let x = (s - symSize.width) / 2
        let y = (s - symSize.height) / 2

        // Tint the symbol warm amber
        let tinted = NSImage(size: symSize)
        tinted.lockFocus()
        NSColor(red: 0.95, green: 0.75, blue: 0.3, alpha: 1).set()
        symbol.draw(at: .zero, from: NSRect(origin: .zero, size: symSize),
                    operation: .sourceOver, fraction: 1)
        NSRect(origin: .zero, size: symSize).fill(using: .sourceAtop)
        tinted.unlockFocus()

        tinted.draw(
            in: NSRect(x: x, y: y, width: symSize.width, height: symSize.height),
            from: .zero,
            operation: .sourceOver,
            fraction: 1
        )
    }

    image.unlockFocus()
    return image
}

// Create iconset directory
let fm = FileManager.default
try? fm.removeItem(atPath: iconsetPath)
try! fm.createDirectory(atPath: iconsetPath, withIntermediateDirectories: true)

// Render all sizes
for (name, px) in sizes {
    let img = renderIcon(size: px)
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: px, pixelsHigh: px,
        bitsPerSample: 8, samplesPerPixel: 4,
        hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0, bitsPerPixel: 0
    )!
    rep.size = NSSize(width: px, height: px)

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    img.draw(in: NSRect(x: 0, y: 0, width: px, height: px),
             from: .zero, operation: .copy, fraction: 1)
    NSGraphicsContext.restoreGraphicsState()

    let data = rep.representation(using: .png, properties: [:])!
    let filePath = "\(iconsetPath)/\(name).png"
    try! data.write(to: URL(fileURLWithPath: filePath))
}

print("Iconset generated at \(iconsetPath)")

// Create Resources directory
let resourcesDir = (icnsOutput as NSString).deletingLastPathComponent
try? fm.createDirectory(atPath: resourcesDir, withIntermediateDirectories: true)

// Convert to .icns
let process = Process()
process.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
process.arguments = ["-c", "icns", iconsetPath, "-o", icnsOutput]
try! process.run()
process.waitUntilExit()

if process.terminationStatus == 0 {
    print("Icon created at \(icnsOutput)")
} else {
    print("iconutil failed with status \(process.terminationStatus)")
}
