import AppKit
import SwiftUI

/// Bundled Lucide SVGs (v0.460.0, ISC — ship Resources/Icons/LICENSE-lucide.txt).
/// Add a case per file name; tinted with `foregroundStyle`.
enum LucideIcon: String, CaseIterable {
    case search, circleX = "circle-x", layoutGrid = "layout-grid", stickyNote = "sticky-note"
    case fileText = "file-text", fileCode = "file-code", file, image, link, layers, list, clock
    case alignLeft = "align-left", type, externalLink = "external-link", folder, copy, trash = "trash-2"
    case chevronsRight = "chevrons-right", chevronDown = "chevron-down", plus, minus, x, pencil
    case brain, tag, palette, inbox, hourglass, circleCheck = "circle-check", triangleAlert = "triangle-alert"
    case clipboardPaste = "clipboard-paste", globe, settings, keyboard, hardDrive = "hard-drive"
    case arrowDownToLine = "arrow-down-to-line", calendar, rotateCcw = "rotate-ccw"

    @MainActor private static var cache: [LucideIcon: NSImage] = [:]

    /// SwiftPM resource bundle. Inside a packaged .app look in Contents/Resources
    /// first — `Bundle.module` fatalErrors there on other machines.
    static let bundleName = "App_App.bundle"
    static let bundle: Bundle = {
        let main = Bundle.main
        for url in [main.resourceURL, main.bundleURL].compactMap({ $0?.appendingPathComponent(bundleName) }) {
            if let b = Bundle(url: url) { return b }
        }
        return Bundle.module
    }()

    @MainActor var image: NSImage? {
        if let hit = Self.cache[self] { return hit }
        guard let url = Self.bundle.url(forResource: rawValue, withExtension: "svg", subdirectory: "Icons"),
              let image = NSImage(contentsOf: url) else { return nil }
        image.isTemplate = true
        Self.cache[self] = image
        return image
    }
}

/// A Lucide icon sized like text: 15 rows/labels · 14 inline/search · 16 toolbars · 18 tabs · 28–30 empty states.
struct Icon: View {
    let icon: LucideIcon
    var size: CGFloat = 15

    init(_ icon: LucideIcon, size: CGFloat = 15) {
        self.icon = icon
        self.size = size
    }

    var body: some View {
        if let image = icon.image {
            Image(nsImage: image).renderingMode(.template).resizable().interpolation(.high)
                .aspectRatio(contentMode: .fit).frame(width: size, height: size)
        } else {
            Color.clear.frame(width: size, height: size)
        }
    }
}

/// The app's own brand glyph (single-color SVG, template, 18×18 in the menu bar).
@MainActor
enum BrandIcon {
    static let image: NSImage = {
        guard let url = LucideIcon.bundle.url(forResource: "brain-4-line", withExtension: "svg", subdirectory: "Icons"),
              let image = NSImage(contentsOf: url) else {
            return NSImage(systemSymbolName: "brain", accessibilityDescription: nil) ?? NSImage()
        }
        image.size = NSSize(width: 18, height: 18)
        image.isTemplate = true
        return image
    }()
}
