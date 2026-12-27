// 撮った画面に見出しを付け、App Store の掲載画像（1320×2868、透過なし）にする。
//
// Usage: swift tools/appstore/compose-screenshots.swift <撮った画面のフォルダ> <書き出し先> <ja|en-US>

import AppKit
import UniformTypeIdentifiers

struct Shot {
    let file: String
    let title: String
    let subtitle: String
}

struct ComposeError: Error, CustomStringConvertible {
    let description: String
}

let canvas = CGSize(width: 1320, height: 2868)
let shotsByLanguage = [
    "ja": [
        Shot(file: "01-home", title: "今月あといくら、ひと目で。", subtitle: "サブスクも支出も、まとめて予算管理"),
        Shot(file: "02-subscriptions", title: "サブスクの払いすぎを防ぐ。", subtitle: "毎月の合計と、次の支払日を一覧で"),
        Shot(file: "03-calendar", title: "引き落とし日を、忘れない。", subtitle: "支払いと支出が並ぶカレンダー"),
        Shot(file: "04-expenses", title: "毎日の支出も、さっと記録。", subtitle: "金額とカテゴリを入れるだけ"),
        Shot(file: "05-analytics", title: "何に使ったか、すぐわかる。", subtitle: "カテゴリ別の割合と、月ごとの推移"),
    ],
    "en-US": [
        Shot(file: "01-home", title: "See what’s left to spend.", subtitle: "Subscriptions and expenses in one budget"),
        Shot(file: "02-subscriptions", title: "Stop overpaying.", subtitle: "Monthly total and next payment dates in one list"),
        Shot(file: "03-calendar", title: "Know every due date.", subtitle: "Payments and expenses on one calendar"),
        Shot(file: "04-expenses", title: "Log expenses fast.", subtitle: "Just an amount, a description, and a category"),
        Shot(file: "05-analytics", title: "See where money goes.", subtitle: "Spending by category and month by month"),
    ],
]

func color(_ hex: Int, alpha: CGFloat = 1) -> NSColor {
    NSColor(
        srgbRed: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255, alpha: alpha
    )
}

// 画面の上の緑と混ざらないよう、地は輪の明るい緑にする。
let topColor = color(0xC9F0DB)
let bottomColor = color(0x8BE3B3)
let textColor = color(0x12291E)
let subtitleColor = color(0x1D5F42)

func text(_ string: String, size: CGFloat, weight: NSFont.Weight, color: NSColor) -> NSAttributedString {
    let paragraph = NSMutableParagraphStyle()
    paragraph.alignment = .center
    return NSAttributedString(string: string, attributes: [
        .font: NSFont.systemFont(ofSize: size, weight: weight),
        .foregroundColor: color,
        .paragraphStyle: paragraph,
    ])
}

/// 上端 [top] から 1 行で描き、下端の位置を返す。
func draw(_ string: NSAttributedString, top: CGFloat) throws -> CGFloat {
    let margin: CGFloat = 60
    let size = string.size()
    guard size.width <= canvas.width - margin * 2 else {
        throw ComposeError(description: "見出しが 1 行に収まらない: \(string.string)")
    }
    string.draw(in: CGRect(x: 0, y: canvas.height - top - size.height, width: canvas.width, height: size.height))
    return top + size.height
}

func compose(_ shot: Shot, from source: URL, to destination: URL) throws {
    let input = source.appendingPathComponent("\(shot.file).png")
    guard let screen = NSImage(contentsOf: input) else {
        throw ComposeError(description: "\(input.path) を読めない")
    }
    // App Store Connect は透過のある PNG を拒否する。
    guard let sRGB = CGColorSpace(name: CGColorSpace.sRGB),
          let context = CGContext(
              data: nil, width: Int(canvas.width), height: Int(canvas.height),
              bitsPerComponent: 8, bytesPerRow: 0, space: sRGB,
              bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
          ) else {
        throw ComposeError(description: "描画先を作れない")
    }
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    defer { NSGraphicsContext.current = nil }

    NSGradient(starting: topColor, ending: bottomColor)?.draw(in: CGRect(origin: .zero, size: canvas), angle: -90)
    let titleBottom = try draw(text(shot.title, size: 88, weight: .heavy, color: textColor), top: 140)
    let textBottom = try draw(
        text(shot.subtitle, size: 46, weight: .semibold, color: subtitleColor), top: titleBottom + 24
    )

    let width = canvas.width * 0.82
    let height = width * screen.size.height / screen.size.width
    let frame = CGRect(
        x: (canvas.width - width) / 2, y: canvas.height - textBottom - 90 - height, width: width, height: height
    )
    let outline = NSBezierPath(roundedRect: frame, xRadius: 114, yRadius: 114)
    context.saveGState()
    context.setShadow(offset: CGSize(width: 0, height: -18), blur: 46, color: color(0x12291E, alpha: 0.4).cgColor)
    NSColor.white.setFill()
    outline.fill()
    context.restoreGState()
    outline.addClip()
    screen.draw(in: frame)

    let output = destination.appendingPathComponent("\(shot.file).png")
    guard let image = context.makeImage(),
          let file = CGImageDestinationCreateWithURL(output as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        throw ComposeError(description: "\(output.path) を作れない")
    }
    CGImageDestinationAddImage(file, image, nil)
    guard CGImageDestinationFinalize(file) else {
        throw ComposeError(description: "\(output.path) に書き込めない")
    }
    print("✓ \(output.path)")
}

let arguments = CommandLine.arguments
guard arguments.count == 4, let shots = shotsByLanguage[arguments[3]] else {
    print("Usage: swift tools/appstore/compose-screenshots.swift <撮った画面のフォルダ> <書き出し先> <ja|en-US>")
    exit(1)
}
let destination = URL(fileURLWithPath: arguments[2], isDirectory: true)
try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: true)
for shot in shots {
    try compose(shot, from: URL(fileURLWithPath: arguments[1], isDirectory: true), to: destination)
}
