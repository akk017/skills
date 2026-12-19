# Skeleton

Minimal SwiftUI Mac app using the design system: tokens (`Theme.swift`), Lucide icons
(`Icons.swift` + `Resources/Icons/*.svg`), building blocks (`Components.swift`) and the
3-pane shell (`MainWindow.swift`).

```sh
swift run        # or open Package.swift in Xcode
```

Start a new app by copying `Sources/App/*` (rename the target, then update
`LucideIcon.bundleName` to `<Package>_<Target>.bundle`). Add icons by dropping the Lucide
SVG into `Resources/Icons/` and adding a case to `LucideIcon`. Replace `brain-4-line.svg`
with your app's own single-color glyph.
