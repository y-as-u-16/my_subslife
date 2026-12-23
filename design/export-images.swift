// design/ の SVG を、アイコンの元の PNG と、iOS の起動画面の PNG に書き出す。
// qlmanage は色が sRGB からずれ、sips は JPEG を経由しないと透過を落とせないため、CGContext に描く。
//
// Usage: swift design/export-images.swift   （リポジトリ直下から）

import AppKit
import UniformTypeIdentifiers

struct ExportError: Error, CustomStringConvertible {
    let description: String
}

let iconSide = 1024
/// 起動画面の画像は元の大きさのまま出る。lib/app/launch_mark.dart の大きさとそろえる。
let launchMarkPoints = 160
let iconDirectory = "frontend/assets/icon"
let launchMarkDirectory = "frontend/ios/Runner/Assets.xcassets/LaunchMark.imageset"

func export(svg: String, to path: String, side: Int, alpha: CGImageAlphaInfo = .premultipliedLast) throws {
    guard let image = NSImage(contentsOfFile: "design/\(svg)") else {
        throw ExportError(description: "design/\(svg) を読めない。リポジトリ直下で実行する")
    }
    guard let sRGB = CGColorSpace(name: CGColorSpace.sRGB),
          let context = CGContext(
              data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
              space: sRGB, bitmapInfo: alpha.rawValue
          ) else {
        throw ExportError(description: "描画先を作れない")
    }
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    image.draw(in: CGRect(x: 0, y: 0, width: side, height: side))
    NSGraphicsContext.current = nil

    let url = URL(fileURLWithPath: path)
    guard let result = context.makeImage(),
          let destination = CGImageDestinationCreateWithURL(
              url as CFURL, UTType.png.identifier as CFString, 1, nil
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
for scale in [2, 3] {
    let side = launchMarkPoints * scale
    try export(svg: "AppIconForeground.svg", to: "\(launchMarkDirectory)/LaunchMark@\(scale)x.png", side: side)
    try export(svg: "LaunchMark-dark.svg", to: "\(launchMarkDirectory)/LaunchMark-dark@\(scale)x.png", side: side)
}
