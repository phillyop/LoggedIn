import AppKit
import CoreGraphics
import Foundation

let outputDirectory = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let canvasSize = 1024

func color(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> CGColor {
    CGColor(red: red / 255, green: green / 255, blue: blue / 255, alpha: 1)
}

func drawIcon(background: CGColor?, door: CGColor, path: CGColor, filename: String) throws {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    guard let context = CGContext(
        data: nil,
        width: canvasSize,
        height: canvasSize,
        bitsPerComponent: 8,
        bytesPerRow: canvasSize * 4,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { throw NSError(domain: "LoggedInIcon", code: 1) }

    context.setFillColor(background ?? CGColor(red: 0, green: 0, blue: 0, alpha: 0))
    context.fill(CGRect(x: 0, y: 0, width: canvasSize, height: canvasSize))
    context.translateBy(x: 0, y: CGFloat(canvasSize))
    context.scaleBy(x: 1, y: -1)

    // A rounded arch reads as an open doorway at both full and small icon sizes.
    let arch = CGMutablePath()
    arch.move(to: CGPoint(x: 310, y: 770))
    arch.addLine(to: CGPoint(x: 310, y: 445))
    arch.addCurve(to: CGPoint(x: 512, y: 243), control1: CGPoint(x: 310, y: 333), control2: CGPoint(x: 400, y: 243))
    arch.addCurve(to: CGPoint(x: 714, y: 445), control1: CGPoint(x: 624, y: 243), control2: CGPoint(x: 714, y: 333))
    arch.addLine(to: CGPoint(x: 714, y: 770))
    context.addPath(arch)
    context.setStrokeColor(door)
    context.setLineWidth(68)
    context.setLineCap(.round)
    context.setLineJoin(.round)
    context.strokePath()

    // A forward path exits through the doorway, ending in a simple arrow.
    let forwardPath = CGMutablePath()
    forwardPath.move(to: CGPoint(x: 512, y: 770))
    forwardPath.addLine(to: CGPoint(x: 512, y: 600))
    forwardPath.addCurve(to: CGPoint(x: 670, y: 442), control1: CGPoint(x: 512, y: 512), control2: CGPoint(x: 582, y: 442))
    forwardPath.addLine(to: CGPoint(x: 770, y: 442))
    context.addPath(forwardPath)
    context.setStrokeColor(path)
    context.setLineWidth(68)
    context.setLineCap(.round)
    context.setLineJoin(.round)
    context.strokePath()

    let arrow = CGMutablePath()
    arrow.move(to: CGPoint(x: 700, y: 360))
    arrow.addLine(to: CGPoint(x: 800, y: 442))
    arrow.addLine(to: CGPoint(x: 700, y: 524))
    context.addPath(arrow)
    context.setStrokeColor(path)
    context.setLineWidth(68)
    context.setLineCap(.round)
    context.setLineJoin(.round)
    context.strokePath()

    guard let cgImage = context.makeImage() else { throw NSError(domain: "LoggedInIcon", code: 2) }
    let bitmap = NSBitmapImageRep(cgImage: cgImage)
    guard let png = bitmap.representation(using: .png, properties: [:]) else { throw NSError(domain: "LoggedInIcon", code: 3) }
    try png.write(to: outputDirectory.appendingPathComponent(filename), options: .atomic)
}

try drawIcon(
    background: color(32, 56, 44),
    door: color(242, 241, 233),
    path: color(197, 214, 107),
    filename: "AppIcon.png"
)
try drawIcon(
    background: color(20, 34, 27),
    door: color(242, 241, 233),
    path: color(197, 214, 107),
    filename: "AppIcon-Dark.png"
)
try drawIcon(
    background: nil,
    door: color(255, 255, 255),
    path: color(255, 255, 255),
    filename: "AppIcon-Tinted.png"
)
