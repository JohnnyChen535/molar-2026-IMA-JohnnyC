// Turns the floor pages of the American Museum of Natural History's printable map
// into the pictures the app shows. Run from the FinalProject folder:
//   swift MapSources/render_amnh_map.swift MapSources/AMNH-Map.pdf MuseumPassport/Maps
// Drawing a PDF page: https://developer.apple.com/documentation/coregraphics/cgpdfpage
import CoreGraphics
import Foundation
import ImageIO

let pdf = CGPDFDocument(URL(fileURLWithPath: CommandLine.arguments[1]) as CFURL)!
let folder = CommandLine.arguments[2]

// On every floor page the plan is a square of 540 points below the legend.
let plan = CGRect(x: 18, y: 18, width: 540, height: 540)
// 4 pixels for each point keeps the small labels sharp when zoomed in.
let scale: CGFloat = 4
let side = Int(plan.width * scale)

// Page 6 is the Lower Level, page 5 is Floor 1, page 4 is Floor 2,
// page 3 is Floor 3, and page 2 is Floor 4.
let names = ["LL", "1", "2", "3", "4"]
for index in 0...4 {
    let page = pdf.page(at: 6 - index)!
    let context = CGContext(data: nil, width: side, height: side,
                            bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: side, height: side))
    // Move the plan's corner to the picture's corner, then draw the page.
    context.scaleBy(x: scale, y: scale)
    context.translateBy(x: -plan.minX, y: -plan.minY)
    context.drawPDFPage(page)

    let output = URL(fileURLWithPath: "\(folder)/amnh-floor-\(names[index]).png")
    let file = CGImageDestinationCreateWithURL(output as CFURL, "public.png" as CFString, 1, nil)!
    CGImageDestinationAddImage(file, context.makeImage()!, nil)
    CGImageDestinationFinalize(file)
    print("Saved", output.path)
}
