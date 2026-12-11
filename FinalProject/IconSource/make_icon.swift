// Draws the app icon: a museum stamp on a notebook page.
// The colors are the same paper and ink as NotebookStyle.swift.
// Run from the FinalProject folder:
//   swift IconSource/make_icon.swift MuseumPassport/Assets.xcassets/AppIcon.appiconset/AppIcon.png
// Core Graphics drawing: https://developer.apple.com/documentation/coregraphics/cgcontext
import CoreGraphics
import Foundation
import ImageIO

let size: CGFloat = 1024
let paper = CGColor(red: 0.96, green: 0.92, blue: 0.82, alpha: 1)
let ink = CGColor(red: 0.42, green: 0.30, blue: 0.18, alpha: 1)

// An app icon has no transparent parts, so the picture has no alpha channel.
let context = CGContext(data: nil, width: Int(size), height: Int(size),
                        bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpace(name: CGColorSpace.sRGB)!,
                        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!

// Paper.
context.setFillColor(paper)
context.fill(CGRect(x: 0, y: 0, width: size, height: size))

// A faint grid, like the map page.
context.setStrokeColor(ink.copy(alpha: 0.13)!)
context.setLineWidth(3)
var line: CGFloat = 64
while line < size {
    context.move(to: CGPoint(x: line, y: 0))
    context.addLine(to: CGPoint(x: line, y: size))
    context.move(to: CGPoint(x: 0, y: line))
    context.addLine(to: CGPoint(x: size, y: line))
    line += 64
}
context.strokePath()

// The stamp is drawn around the center and turned a little, like a real ink stamp.
context.translateBy(x: size / 2, y: size / 2)
context.rotate(by: 0.14)

// Cover the grid inside the stamp, so the building is easy to read.
context.setFillColor(paper)
context.fillEllipse(in: CGRect(x: -370, y: -370, width: 740, height: 740))

// Two rings.
context.setStrokeColor(ink)
context.setLineWidth(36)
context.strokeEllipse(in: CGRect(x: -370, y: -370, width: 740, height: 740))
context.setLineWidth(10)
context.strokeEllipse(in: CGRect(x: -300, y: -300, width: 600, height: 600))

// Dots between the rings.
context.setFillColor(ink)
for step in 0..<24 {
    let angle = CGFloat(step) * 2 * .pi / 24
    let x = cos(angle) * 326
    let y = sin(angle) * 326
    context.fillEllipse(in: CGRect(x: x - 8, y: y - 8, width: 16, height: 16))
}

// The museum: a roof, a beam, four columns, and two steps.
context.move(to: CGPoint(x: -185, y: 78))
context.addLine(to: CGPoint(x: 0, y: 178))
context.addLine(to: CGPoint(x: 185, y: 78))
context.closePath()
context.fillPath()

context.fill(CGRect(x: -170, y: 42, width: 340, height: 22))

var column: CGFloat = -150
for _ in 0..<4 {
    context.fill(CGRect(x: column, y: -112, width: 42, height: 140))
    column += 86
}

context.fill(CGRect(x: -178, y: -146, width: 356, height: 22))
context.fill(CGRect(x: -200, y: -180, width: 400, height: 22))

// Save the picture as a PNG file.
let output = URL(fileURLWithPath: CommandLine.arguments[1])
let file = CGImageDestinationCreateWithURL(output as CFURL, "public.png" as CFString, 1, nil)!
CGImageDestinationAddImage(file, context.makeImage()!, nil)
CGImageDestinationFinalize(file)
print("Saved", output.path)
