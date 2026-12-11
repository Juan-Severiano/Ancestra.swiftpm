import AppKit
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let output = CommandLine.arguments[1]
let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
let context = CGContext(data: nil, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 0,
                        space: colorSpace, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
context.setFillColor(CGColor(red: 0.16, green: 0.29, blue: 0.22, alpha: 1))
context.fill(CGRect(x: 0, y: 0, width: 1024, height: 1024))
let cream = CGColor(red: 0.97, green: 0.95, blue: 0.87, alpha: 1)
let sage = CGColor(red: 0.72, green: 0.79, blue: 0.63, alpha: 1)
context.setStrokeColor(cream)
context.setLineWidth(26)
context.setLineCap(.round)
context.move(to: CGPoint(x: 512, y: 268))
context.addLine(to: CGPoint(x: 512, y: 448))
context.addCurve(to: CGPoint(x: 328, y: 662), control1: CGPoint(x: 512, y: 560), control2: CGPoint(x: 328, y: 510))
context.strokePath()
context.move(to: CGPoint(x: 512, y: 448))
context.addCurve(to: CGPoint(x: 696, y: 662), control1: CGPoint(x: 512, y: 560), control2: CGPoint(x: 696, y: 510))
context.strokePath()
for (x, y, fill) in [(328.0, 684.0, cream), (696.0, 684.0, sage), (512.0, 284.0, cream)] {
    context.setFillColor(fill)
    context.fillEllipse(in: CGRect(x: x - 76, y: y - 76, width: 152, height: 152))
}
// A leaf above the trunk adds the idea of a living, growing family.
context.setFillColor(sage)
context.move(to: CGPoint(x: 512, y: 570))
context.addCurve(to: CGPoint(x: 512, y: 810), control1: CGPoint(x: 390, y: 642), control2: CGPoint(x: 420, y: 748))
context.addCurve(to: CGPoint(x: 512, y: 570), control1: CGPoint(x: 604, y: 748), control2: CGPoint(x: 634, y: 642))
context.fillPath()
let image = context.makeImage()!
let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath: output) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(destination, image, nil)
precondition(CGImageDestinationFinalize(destination))
