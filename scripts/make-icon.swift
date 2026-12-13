import AppKit
let S: CGFloat = 1024
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
// macOS icon grid: 824pt body centered, ~185pt corner radius
let body = NSRect(x: 100, y: 100, width: 824, height: 824)
let path = NSBezierPath(roundedRect: body, xRadius: 185, yRadius: 185)
// drop shadow
NSGraphicsContext.saveGraphicsState()
let sh = NSShadow(); sh.shadowColor = NSColor.black.withAlphaComponent(0.3); sh.shadowBlurRadius = 24; sh.shadowOffset = NSSize(width: 0, height: -10); sh.set()
NSColor.black.setFill(); path.fill()
NSGraphicsContext.restoreGraphicsState()
NSGradient(colors: [NSColor(srgbRed: 0.18, green: 0.62, blue: 1.0, alpha: 1), NSColor(srgbRed: 0.32, green: 0.25, blue: 0.86, alpha: 1)])!.draw(in: path, angle: -60)
// soft top highlight
NSGraphicsContext.saveGraphicsState(); path.addClip()
NSGradient(colors: [NSColor.white.withAlphaComponent(0.18), NSColor.white.withAlphaComponent(0)])!.draw(in: NSRect(x: 100, y: 512, width: 824, height: 412), angle: -90)
NSGraphicsContext.restoreGraphicsState()
// symbol
let cfg = NSImage.SymbolConfiguration(pointSize: 470, weight: .semibold).applying(.init(paletteColors: [.white]))
let sym = NSImage(systemSymbolName: "arrow.triangle.branch", accessibilityDescription: nil)!.withSymbolConfiguration(cfg)!
let sz = sym.size
NSGraphicsContext.saveGraphicsState()
let s2 = NSShadow(); s2.shadowColor = NSColor.black.withAlphaComponent(0.25); s2.shadowBlurRadius = 18; s2.shadowOffset = NSSize(width: 0, height: -8); s2.set()
sym.draw(in: NSRect(x: (S - sz.width)/2, y: (S - sz.height)/2, width: sz.width, height: sz.height))
NSGraphicsContext.restoreGraphicsState()
NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
