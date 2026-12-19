import AppKit
import SwiftUI

/// Flat color tokens (light + dark). Solid colors only — no materials.
/// Neutrals: Slate (OKLCH). Accent / tags: Firefox Dev Edition OKLCH ramps
/// (see references/colors-firefox-dev.json). Never hard-code colors in views.
enum Theme {
    static func dynamic(light: NSColor, dark: NSColor) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light
        })
    }

    static func hex(_ value: UInt32, _ alpha: CGFloat = 1) -> NSColor {
        NSColor(srgbRed: CGFloat((value >> 16) & 0xFF) / 255, green: CGFloat((value >> 8) & 0xFF) / 255,
                blue: CGFloat(value & 0xFF) / 255, alpha: alpha)
    }
    static let white = hex(0xFFFFFF)
    static func white(_ a: CGFloat) -> NSColor { NSColor(white: 1, alpha: a) }
    static func black(_ a: CGFloat) -> NSColor { NSColor(white: 0, alpha: a) }

    // Slate scale (OKLCH)
    static let slate50 = OKLCH.color(98.4, 0.003, 247.858)
    static let slate100 = OKLCH.color(96.8, 0.007, 247.896)
    static let slate200 = OKLCH.color(92.9, 0.013, 255.508)
    static let slate400 = OKLCH.color(70.4, 0.040, 256.788)
    static let slate500 = OKLCH.color(55.4, 0.046, 257.417)
    static let slate600 = OKLCH.color(44.6, 0.043, 257.281)
    static let slate800 = OKLCH.color(27.9, 0.041, 260.031)
    static let slate900 = OKLCH.color(20.8, 0.042, 265.755)
    static let slate950 = OKLCH.color(12.9, 0.042, 264.695)

    static let sidebar = dynamic(light: slate100, dark: slate900)
    static let content = dynamic(light: slate50, dark: slate950)
    static let panel = dynamic(light: slate50, dark: slate900)
    static let card = dynamic(light: white, dark: slate900)
    static let cardBorder = dynamic(light: black(0.10), dark: white(0.10))
    static let thumbBackground = dynamic(light: slate100, dark: slate950)
    static let hover = dynamic(light: black(0.05), dark: white(0.06))
    static let selectedRow = dynamic(light: black(0.10), dark: white(0.10))
    static let divider = dynamic(light: black(0.10), dark: white(0.10))
    static let field = dynamic(light: black(0.05), dark: white(0.10))
    static let primary = dynamic(light: slate900, dark: slate50)
    static let secondary = dynamic(light: slate600, dark: slate400)
    static let tertiary = dynamic(light: slate500, dark: slate500)

    /// json accent.primary: light blue-60, dark cyan-30.
    static let accent = dynamic(light: OKLCH.color(55, 0.24, 260), dark: OKLCH.color(76, 0.14, 205))
    static let onAccent = dynamic(light: white, dark: slate950)
    /// Success ("Saved").
    static let attention = dynamic(light: hex(0x2AC3A2), dark: hex(0x54FFBD))

    /// Tag pills: index 0 neutral, then red … pink. Light = step 10 on 80, dark = 90 on 10.
    static let tagHues: [Double] = [15, 50, 90, 145, 205, 260, 290, 315, 360]
    static let tagBackgrounds: [Color] = [dynamic(light: slate200, dark: slate800)] + tagHues.map {
        dynamic(light: OKLCH.color(90, 0.10, $0), dark: OKLCH.color(34, 0.14, $0))
    }
    static let tagForegrounds: [Color] = [dynamic(light: slate800, dark: slate50)] + tagHues.map {
        dynamic(light: OKLCH.color(41, 0.17, $0), dark: OKLCH.color(90, 0.10, $0))
    }
}

/// OKLCH → sRGB (Björn Ottosson's OKLab), gamut-clamped.
enum OKLCH {
    static func color(_ lightness: Double, _ chroma: Double, _ hue: Double, alpha: CGFloat = 1) -> NSColor {
        let L = lightness / 100, h = hue * .pi / 180
        let a = chroma * cos(h), b = chroma * sin(h)
        let l_ = L + 0.3963377774 * a + 0.2158037573 * b
        let m_ = L - 0.1055613458 * a - 0.0638541728 * b
        let s_ = L - 0.0894841775 * a - 1.2914855480 * b
        let l = l_ * l_ * l_, m = m_ * m_ * m_, s = s_ * s_ * s_
        func encode(_ x: Double) -> Double {
            let c = min(max(x, 0), 1)
            return c <= 0.0031308 ? 12.92 * c : 1.055 * pow(c, 1 / 2.4) - 0.055
        }
        return NSColor(srgbRed: encode(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
                       green: encode(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
                       blue: encode(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s), alpha: alpha)
    }
}

/// Stable, automatic tag color (FNV-1a of the lowercased name). No picker.
enum TagPalette {
    static func index(for name: String) -> Int {
        var h: UInt64 = 0xcbf29ce484222325
        for b in name.lowercased().utf8 { h ^= UInt64(b); h = h &* 0x100000001b3 }
        return Int(h % UInt64(Theme.tagBackgrounds.count))
    }
    static func background(for name: String) -> Color { Theme.tagBackgrounds[index(for: name)] }
    static func foreground(for name: String) -> Color { Theme.tagForegrounds[index(for: name)] }
}
