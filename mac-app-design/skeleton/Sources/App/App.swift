import AppKit
import SwiftUI

/// Skeleton app: one window with the design system's 3-pane shell.
@main
struct SkeletonApp: App {
    var body: some Scene {
        Window("App", id: "main") {
            MainWindow()
                .tint(Theme.accent) // every window root
                .frame(minWidth: 980, minHeight: 600)
        }
        .windowStyle(.hiddenTitleBar)
    }
}
