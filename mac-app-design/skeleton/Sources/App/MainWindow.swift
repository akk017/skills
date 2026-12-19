import SwiftUI

/// 3-pane shell: sidebar 248 | content | detail panel (shown when something is selected).
struct MainWindow: View {
    @State private var page = "All Items"
    @State private var query = ""
    @State private var selected: String?
    @AppStorage("sidebar.kindsCollapsed") private var kindsCollapsed = false
    let items = ["Walnut Desk", "Brass Lamp", "Velvet Sofa"]

    var body: some View {
        HStack(spacing: 0) {
            sidebar.frame(width: 248)
            Hairline(vertical: true)
            content.frame(maxWidth: .infinity)
            if let selected {
                Hairline(vertical: true)
                detail(selected).frame(width: 420)
                    .transition(.move(edge: .trailing))
            }
        }
        .background(Theme.content)
        .foregroundStyle(Theme.primary)
        .animation(.snappy(duration: 0.2), value: selected)
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 1) {
            Color.clear.frame(height: 38) // traffic lights
            SidebarRow(title: "All Items", icon: .layoutGrid, selected: page == "All Items") { page = "All Items" }
            SidebarRow(title: "Search", icon: .search, selected: page == "Search") { page = "Search" }
            SidebarRow(title: "Trash", icon: .trash, selected: page == "Trash") { page = "Trash" }
            SectionHeader(title: "Kind", collapsed: $kindsCollapsed)
            if !kindsCollapsed {
                SidebarRow(title: "Text", icon: .stickyNote, selected: page == "Text") { page = "Text" }
                SidebarRow(title: "Links", icon: .link, selected: page == "Links") { page = "Links" }
                SidebarRow(title: "Images", icon: .image, selected: page == "Images") { page = "Images" }
            }
            Spacer()
        }
        .padding(.horizontal, 10)
        .background(Theme.sidebar)
    }

    private var content: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Image(nsImage: BrandIcon.image).renderingMode(.template).resizable()
                    .frame(width: 17, height: 17).foregroundStyle(Theme.secondary)
                Text("Library").foregroundStyle(Theme.secondary)
                Text("/").foregroundStyle(Theme.tertiary)
                Text(page)
                Spacer()
                Text("\(items.count) items").foregroundStyle(Theme.tertiary)
            }
            .font(.system(size: 13.5))
            .padding(.horizontal, 20)
            .frame(height: 46)
            if page == "Search" {
                SearchBar(text: $query, prompt: #"Words, or title contains "walnut""#)
                    .padding(.horizontal, 20).padding(.bottom, 14)
                Hairline()
            }
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 250, maximum: 340), spacing: 16)], spacing: 16) {
                    ForEach(items, id: \.self) { item in
                        card(item).onTapGesture { selected = item }
                    }
                }
                .padding(.horizontal, 28).padding(.vertical, 18)
            }
        }
    }

    private func card(_ title: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Theme.thumbBackground.frame(height: 170)
            HStack(spacing: 7) {
                Icon(.stickyNote, size: 15).foregroundStyle(Theme.secondary)
                Text(title).font(.system(size: 14.5, weight: .semibold)).lineLimit(1)
            }
            .padding(.horizontal, 12)
            TagChip(name: "design", small: true).padding(.horizontal, 12).padding(.bottom, 12)
        }
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous)
            .strokeBorder(selected == title ? Theme.accent : Theme.cardBorder, lineWidth: selected == title ? 2 : 1))
        // No shadow — hover/selection is shown with the border.
    }

    private func detail(_ title: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                IconButton(icon: .chevronsRight, help: "Close") { selected = nil }
                Spacer()
                IconButton(icon: .copy, help: "Copy") {}
                IconButton(icon: .trash, help: "Move to Trash") {}
            }
            .frame(height: 46)
            Text(title).font(.system(size: 30, weight: .bold)).padding(.bottom, 18)
            PropertyRow(icon: .list, label: "Tags") { TagChip(name: "design") }
            PropertyRow(icon: .clock, label: "Created time") { Text("Today") }
            PropertyRow(icon: .alignLeft, label: "Note") { Text("Empty").foregroundStyle(Theme.tertiary) }
            Spacer()
        }
        .padding(.horizontal, 30)
        .background(Theme.panel)
    }
}
