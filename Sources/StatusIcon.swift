import AppKit

enum StatusIcon {
    private static let pointSize: CGFloat = 14
    private static let spacing: CGFloat = 5

    static func compose(_ symbolNames: [String]) -> NSImage {
        let config = NSImage.SymbolConfiguration(pointSize: pointSize, weight: .medium)
        let images = symbolNames.compactMap {
            NSImage(systemSymbolName: $0, accessibilityDescription: $0)?
                .withSymbolConfiguration(config)
        }

        guard !images.isEmpty else {
            return single(Symbol.sleep)
        }

        let totalWidth = images.reduce(CGFloat(0)) { $0 + $1.size.width }
            + spacing * CGFloat(images.count - 1)
        let height = images.map(\.size.height).max() ?? pointSize

        let composite = NSImage(
            size: NSSize(width: totalWidth, height: height),
            flipped: false
        ) { bounds in
            var x: CGFloat = 0
            for img in images {
                let y = (bounds.height - img.size.height) / 2
                img.draw(
                    at: NSPoint(x: x, y: y),
                    from: .zero,
                    operation: .sourceOver,
                    fraction: 1
                )
                x += img.size.width + spacing
            }
            return true
        }
        composite.isTemplate = true
        return composite
    }

    static func single(_ symbolName: String) -> NSImage {
        let config = NSImage.SymbolConfiguration(pointSize: pointSize, weight: .medium)
        let image = NSImage(systemSymbolName: symbolName, accessibilityDescription: symbolName)?
            .withSymbolConfiguration(config) ?? NSImage()
        image.isTemplate = true
        return image
    }
}
