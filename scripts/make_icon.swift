import AppKit

let folder = URL(filePath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
let bars: [CGFloat] = [0.3, 0.55, 0.85, 1, 0.85, 0.55, 0.3]

for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let size = CGFloat(points * scale)
        let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size), bitsPerSample: 8, samplesPerPixel: 4,
            hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
        let tile = NSRect(x: 0, y: 0, width: size, height: size).insetBy(dx: size * 0.098, dy: size * 0.098)
        let shape = NSBezierPath(roundedRect: tile, xRadius: tile.width * 0.225, yRadius: tile.width * 0.225)
        NSGradient(starting: NSColor(white: 0.17, alpha: 1), ending: NSColor(white: 0.02, alpha: 1))!.draw(in: shape, angle: -90)
        NSColor(white: 1, alpha: 0.16).setStroke()
        shape.lineWidth = max(1, size * 0.004)
        shape.stroke()
        NSColor.white.setFill()
        let width = size * 0.046, gap = size * 0.038
        let start = size / 2 - (CGFloat(bars.count) * width + CGFloat(bars.count - 1) * gap) / 2
        for (i, bar) in bars.enumerated() {
            let height = size * 0.4 * bar
            let rect = NSRect(x: start + CGFloat(i) * (width + gap), y: (size - height) / 2, width: width, height: height)
            NSBezierPath(roundedRect: rect, xRadius: width / 2, yRadius: width / 2).fill()
        }
        let name = "icon_\(points)x\(points)\(scale == 2 ? "@2x" : "").png"
        try bitmap.representation(using: .png, properties: [:])!.write(to: folder.appending(path: name))
    }
}
