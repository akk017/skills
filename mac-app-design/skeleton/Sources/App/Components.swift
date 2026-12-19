import SwiftUI

// Minimal building blocks. Rules: no shadows, bare icon buttons, 1px dividers,
// "Empty" in tertiary for blank values, every icon-only control has .help().

/// Sidebar navigation row: icon 15 (secondary, 18pt column) + label, hover fill, selected fill + medium.
struct SidebarRow: View {
    let title: String
    let icon: LucideIcon
    let selected: Bool
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Icon(icon, size: 15).foregroundStyle(Theme.secondary).frame(width: 18)
                Text(title).lineLimit(1)
                Spacer()
            }
            .font(.system(size: 13.5, weight: selected ? .medium : .regular))
            .foregroundStyle(Theme.primary)
            .padding(.horizontal, 8)
            .frame(height: 28)
            .background(selected ? Theme.selectedRow : hovering ? Theme.hover : .clear,
                        in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
    }
}

/// Collapsible section header (persist with @AppStorage("sidebar.<name>Collapsed")).
struct SectionHeader: View {
    let title: String
    @Binding var collapsed: Bool

    var body: some View {
        Button { withAnimation(.snappy(duration: 0.18)) { collapsed.toggle() } } label: {
            HStack {
                Text(title).font(.system(size: 11.5, weight: .medium)).foregroundStyle(Theme.secondary)
                Spacer()
                Icon(.chevronDown, size: 12).foregroundStyle(Theme.tertiary)
                    .rotationEffect(.degrees(collapsed ? -90 : 0))
            }
            .padding(.horizontal, 8)
            .frame(height: 24)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, 12)
    }
}

/// Detail-panel row: [icon + gray label, 132 wide] [value with hover fill].
struct PropertyRow<Value: View>: View {
    let icon: LucideIcon
    let label: String
    @ViewBuilder var value: Value
    @State private var hovering = false

    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 8) {
                Icon(icon, size: 15).frame(width: 18)
                Text(label).lineLimit(1)
            }
            .foregroundStyle(Theme.secondary)
            .frame(width: 132, alignment: .leading)
            value
                .frame(maxWidth: .infinity, minHeight: 30, alignment: .leading)
                .padding(.horizontal, 6)
                .background(hovering ? Theme.hover : .clear, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                .onHover { hovering = $0 }
        }
        .font(.system(size: 14))
    }
}

/// Bare icon button: glyph only — no background, no border.
struct IconButton: View {
    let icon: LucideIcon
    let help: String
    var size: CGFloat = 16
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Icon(icon, size: size).frame(width: size + 6, height: size + 6).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(Theme.secondary)
        .help(help)
    }
}

/// Colored tag pill (stable color per name).
struct TagChip: View {
    let name: String
    var small = false

    var body: some View {
        Text(name)
            .font(.system(size: small ? 11.5 : 13))
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, small ? 6 : 7)
            .padding(.vertical, small ? 1.5 : 2.5)
            .foregroundStyle(TagPalette.foreground(for: name))
            .background(TagPalette.background(for: name), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
    }
}

/// Compact input: ~38pt, icon + text vertically centered, even padding, focus = accent border inside.
struct SearchBar: View {
    @Binding var text: String
    var prompt = "Search"
    @FocusState private var focused: Bool

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Icon(.search, size: 15).foregroundStyle(Theme.secondary)
            TextField("", text: $text, prompt: Text(prompt).foregroundStyle(Theme.tertiary))
                .textFieldStyle(.plain)
                .font(.system(size: 14))
                .focused($focused)
            if !text.isEmpty {
                IconButton(icon: .circleX, help: "Clear", size: 14) { text = "" }
            }
        }
        .focusEffectDisabled()
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity, minHeight: 38)
        .background(Theme.field, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous)
            .strokeBorder(focused ? Theme.accent.opacity(0.6) : Theme.divider))
        .animation(.easeOut(duration: 0.12), value: focused)
    }
}

/// 1px separator between regions (use instead of boxes/backgrounds).
struct Hairline: View {
    var vertical = false
    var body: some View {
        Theme.divider.frame(width: vertical ? 1 : nil, height: vertical ? nil : 1)
    }
}
