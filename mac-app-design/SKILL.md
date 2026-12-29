---
name: mac-app-design
description: Design and styling rules for the user's native macOS SwiftUI apps (MiniBrain at ~/Projects/mb, todo-sys at ~/projects/todo-sys) — flat Firefox-Dev-token theme, Lucide icons, minimal chrome. Use whenever building, restyling or reviewing any view, panel, window, button, list, popup, empty state or settings screen in these repos, or when the user says the UI "looks off", asks for a "clean/minimal" look, or mentions shadows, borders, padding, alignment or icons.
---

# Mac app design (MiniBrain / todo-sys)

**Full token tables, sizes and component specs:** `~/projects/todo-sys/DESIGN-SYSTEM-MAC.md`.
**Live code (source of truth when the doc disagrees):** `~/Projects/mb/Sources/MiniBrainUI/Library/LibraryTheme.swift` (Theme, TagPalette, OKLCH), `Icons.swift` (Lucide `Icon`, `MenuBarIcon`), `LibraryView.swift`, `SearchPage.swift`, `Markdown.swift`, `MarkdownEditor.swift`.

## The one rule: as minimal as possible

The user repeatedly strips chrome. Default to **less**:

- **No shadows.** Not on cards (even on hover), not on dropdowns/suggestion lists, not on buttons. Hover = border/fill change only. (The design doc still lists card and dropdown shadows — that is outdated.)
- **Icon buttons are bare.** No background fill, no border, no capsule behind an icon button. Just the glyph (`.buttonStyle(.plain)`, `Theme.secondary`, accent when active), a `.contentShape(Rectangle())` hit area and `.help()`. Reveal on hover when it's secondary (e.g. the code-block Copy button).
- **No confirmation dialogs anywhere.** Destructive actions act immediately and stay recoverable (Delete → Trash; Trash has Put Back / Delete Permanently / Empty Trash).
- **No helper clutter.** No "Try these examples" blocks or long hint paragraphs under inputs. Show errors inline only when there is one.
- **Compact controls.** Search/text inputs ~38pt tall, text and icon **vertically centered** (`HStack(alignment: .center)`), even padding (≈14 h / 9 v), radius 8.
- Separate regions with a **1px `Theme.divider` line**, not boxes or backgrounds.

## Surfaces & color
- Solid flat tokens only (`Theme.sidebar / content / panel / card / field / divider / hover / selectedRow`); no materials, vibrancy or glass. Never hard-code colors in views; always light+dark via `Theme.dynamic`.
- Text: `primary` content, `secondary` labels/icons, `tertiary` placeholders, counts and "Empty".
- Accent only for selection borders (2px cards, 1.5px fields), focus, active state. Errors = system orange text; destructive = system red role.
- Tags/kind pills: automatic stable color from `TagPalette` (FNV-1a hash), never a picker.
- `.tint(Theme.accent)` on every window root.

## Type & icons
- SF Pro with explicit sizes (`.system(size:)`): title 30 bold · body 14 · sidebar 13.5 · controls 13–14 · captions 12 · section headers 11.5 medium secondary · monospace for query/code.
- One line + tail truncation for titles; **middle** truncation for URLs/paths; fixed-height card slots so text never changes heights.
- **Lucide** SVG icons via `Icon(.name, size:)` (15 rows/labels, 14 inline/search, 16 toolbars). SF Symbols only in native menus and system toolbars. Brand mark = the app's own glyph (`MenuBarIcon.image`, `brain-4-line.svg`), not Lucide `brain`.

## Layout patterns
- Window: sidebar 248 | divider | content | divider | detail panel (resizable, persisted). Title bar hidden; sidebar starts 38pt down.
- Sidebar: All Items · Search · Today · Trash, then **collapsible sections** (Kind, Tags, Colors) with persisted `@AppStorage("sidebar.<x>Collapsed")`. No search box in the sidebar — search is its own page.
- Detail panel: property rows (`icon + label` 132pt gray column | value with hover fill); blank values read "Empty"; inline editing (Return/blur saves, Esc cancels).
- Popups/suggestions hang **below** their field, aligned with the text, plain card + 1px divider border, no shadow; ↑/↓, Tab/Return, Esc.
- Big editing tasks open a **separate resizable window** (e.g. Markdown editor: line-number gutter, toolbar, live preview side panel, autosave, footer word count), remembered frame via `setFrameAutosaveName`.
- Settings: separate resizable window (min 600×420), grouped forms, captions in footers.
- Empty screens: `ContentUnavailableView` with a one-line next step.

## Behavior that is part of the design
- Keyboard-complete; app shortcuts never fire while typing in a field; click outside ends editing; ⌘F opens Search.
- Motion: `.snappy(0.15–0.2)` for state, `.easeOut(0.12)` for focus/hover reveals.
- Every icon-only control has `.help()`.

## Build setup (new app)
Template in this skill: `~/.claude/skills/mac-app-design/build-template/` (Makefile + `scripts/`, generalised from `~/Projects/mb`). For a new SwiftPM app:
- Copy `Makefile` and `scripts/` into the repo and `chmod +x scripts/*.sh`. Set `APP` (= executable product name) and `BUNDLE_ID` at the top of the Makefile. Add `Resources/Info.plist` (`CFBundleExecutable` = `APP`, version `__VERSION__`) and optionally `Resources/AppIcon.icns`.
- Targets: `make build | run | test | app | dmg | install | clean`. `app` → `dist/$APP.app`: ad-hoc signed, with a build stamp, and SwiftPM `*.bundle` resources copied into `Contents/Resources`. `install` replaces `/Applications/$APP.app` and relaunches it.
- Resources: load them through a bundle lookup that checks `Bundle.main.resourceURL/<App>_<Target>.bundle` before `Bundle.module`, as in mb's `Icons.swift`. Otherwise the shipped .app crashes on other machines.
- `CLT_FIX=1` only when Command Line Tools builds fail with a stale `*.private.swiftinterface` or a `SwiftBridging` redefinition error. Leave it off otherwise, because it can break a healthy toolchain.
- `.gitignore`: `.build/`, `.build-tools/`, `dist/`.

## Checking your work
- Render a snapshot (throwaway test: `NSHostingView` → `bitmapImageRepForCachingDisplay` → PNG, force `.aqua` appearance and a `Theme.panel` background) and look at it before saying the UI is done. Delete the snapshot test afterwards.
- Checklist: tokens only · no shadows · bare icon buttons · no dialogs · centered text in inputs · dividers not boxes · light + dark.
