// design/ の SVG を、アイコンの元の PNG と、iOS の起動画面の PNG に書き出す。
// qlmanage は色が sRGB からずれ、sips は JPEG を経由しないと透過を落とせないため、CGContext に描く。
//
// Usage: swift design/export-images.swift   （リポジトリ直下から）

import AppKit
import UniformTypeIdentifiers

struct ExportError: Error, CustomStringConvertible {
    let description: String
}

enum Colors {
    case sRGB
    /// iOS の起動画面は、数値を Display P3 として出す。その換算をした数値を、sRGB の札のまま保存する。
    case launchScreen
}

let iconSide = 1024
/// 起動画面の画像は元の大きさのまま出る。lib/app/launch_mark.dart の大きさとそろえる。
let launchMarkPoints = 160
let iconDirectory = "frontend/assets/icon"
let assetCatalog = "frontend/ios/Runner/Assets.xcassets"

func render(_ image: NSImage, side: Int, colors: Colors, alpha: CGImageAlphaInfo) throws -> CGImage {
    let spaceName = colors == .sRGB ? CGColorSpace.sRGB : CGColorSpace.displayP3
    guard let space = CGColorSpace(name: spaceName),
          let sRGB = CGColorSpace(name: CGColorSpace.sRGB),
          let context = CGContext(
              data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
              space: space, bitmapInfo: alpha.rawValue
          ) else {
        throw ExportError(description: "描画先を作れない")
    }
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    image.draw(in: CGRect(x: 0, y: 0, width: side, height: side))
    NSGraphicsContext.current = nil
    guard let result = context.makeImage()?.copy(colorSpace: sRGB) else {
        throw ExportError(description: "画像を作れない")
    }
    return result
}

func export(
    svg: String, to path: String, side: Int,
    colors: Colors = .sRGB, alpha: CGImageAlphaInfo = .premultipliedLast
) throws {
    guard let image = NSImage(contentsOfFile: "design/\(svg)") else {
        throw ExportError(description: "design/\(svg) を読めない。リポジトリ直下で実行する")
    }
    let result = try render(image, side: side, colors: colors, alpha: alpha)
    guard let destination = CGImageDestinationCreateWithURL(
        URL(fileURLWithPath: path) as CFURL, UTType.png.identifier as CFString, 1, nil
    ) else {
        throw ExportError(description: "\(path) を作れない")
    }
    CGImageDestinationAddImage(destination, result, nil)
    guard CGImageDestinationFinalize(destination) else {
        throw ExportError(description: "\(path) に書き込めない")
    }
    print("✓ \(path) \(side)px")
}

try export(svg: "AppIcon.svg", to: "\(iconDirectory)/app_icon.png", side: iconSide, alpha: .noneSkipLast)
try export(svg: "AppIconForeground.svg", to: "\(iconDirectory)/app_icon_foreground.png", side: iconSide)
for (name, colors) in [("LaunchMark", Colors.sRGB), ("LaunchScreenMark", .launchScreen)] {
    for (svg, suffix) in [("AppIconForeground.svg", ""), ("LaunchMark-dark.svg", "-dark")] {
        for scale in [2, 3] {
            try export(
                svg: svg, to: "\(assetCatalog)/\(name).imageset/\(name)\(suffix)@\(scale)x.png",
                side: launchMarkPoints * scale, colors: colors
            )
        }
    }
}
