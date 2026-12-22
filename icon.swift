// Draws PlayKey's icon (the family blue tile shared with Sift and Sill, white play and pause) to the PNG path given as the first argument. Run by build.sh.
import AppKit
let s = 1024.0
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024, bitsPerSample: 8, samplesPerPixel: 4,
                           hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
func rgb(_ h: Int) -> NSColor { NSColor(red: CGFloat(h >> 16 & 255) / 255, green: CGFloat(h >> 8 & 255) / 255, blue: CGFloat(h & 255) / 255, alpha: 1) }

// Apple's icon grid: 824pt tile centred in 1024
let tile = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 186, yRadius: 186)
NSGradient(starting: rgb(0x56B9FF), ending: rgb(0x1560DC))!.draw(in: tile, angle: -90)

let white = rgb(0xF8F5FA), pale = rgb(0xD6E9FF)
let play = NSBezierPath()
play.move(to: NSPoint(x: 290, y: 352)); play.line(to: NSPoint(x: 290, y: 672)); play.line(to: NSPoint(x: 530, y: 512)); play.close()
play.lineJoinStyle = .round; play.lineWidth = 56
white.set(); play.fill(); play.stroke()

pale.set()
for x in [618.0, 734.0] { NSBezierPath(roundedRect: NSRect(x: x, y: 324, width: 76, height: 376), xRadius: 30, yRadius: 30).fill() }

try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
