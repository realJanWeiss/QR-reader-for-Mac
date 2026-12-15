import SwiftUI

struct HistoryRow: View {
    let item: HistoryItem
    let isSelected: Bool
    let remove: () -> Void
    private let content: ScanContent
    @State private var isHovered = false

    init(item: HistoryItem, isSelected: Bool, remove: @escaping () -> Void) {
        self.item = item
        self.isSelected = isSelected
        self.remove = remove
        content = ScanContent(item.payload)
    }

    var body: some View {
        let summary = summary
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: summary.icon)
                .font(.system(size: 17))
                .frame(width: 22)
                .foregroundStyle(.secondary)
                .accessibilityLabel(summary.category)
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline) {
                    Text(summary.title)
                        .font(.headline)
                        .lineLimit(isSelected ? nil : 1)
                    Spacer(minLength: 4)
                    Text(item.dateScanned, style: .time)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize()
                }
                if !summary.detail.isEmpty {
                    Text(summary.detail)
                        .foregroundStyle(.secondary)
                        .lineLimit(isSelected ? nil : 2)
                        .textSelection(.enabled)
                        .allowsHitTesting(isSelected)
                }
                HStack(spacing: 8) {
                    actions
                    Spacer()
                    if isHovered {
                        Button("Delete", systemImage: "trash", role: .destructive, action: remove)
                            .labelStyle(.iconOnly)
                            .help("Delete from History")
                    }
                }
                .buttonStyle(HistoryActionStyle())
                .padding(.top, 2)
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onHover { isHovered = $0 }
        .contextMenu {
            actions
            Divider()
            Button("Delete", systemImage: "trash", role: .destructive, action: remove)
        }
        .accessibilityAction(named: "Delete", remove)
    }

    @ViewBuilder private var actions: some View {
        switch content {
        case .website(let url):
            Link("Open", destination: url)
        case .contacts:
            SaveContactsButton(vCard: item.payload)
        case .text:
            EmptyView()
        }
        Button("Copy") {
            let board = NSPasteboard.general
            board.clearContents()
            board.writeObjects([content.clipboardValue])
        }
    }

    private var summary: (icon: String, category: String, title: String, detail: String) {
        switch content {
        case .website(let url):
            return ("link", "Website", url.host ?? "Website", url.absoluteString)
        case .contacts, .text:
            let lines = content.formattedText().trimmingCharacters(in: .whitespacesAndNewlines)
                .split(maxSplits: 1, whereSeparator: \.isNewline)
            let (icon, category) = if case .contacts = content {
                ("person.crop.circle", "Contact")
            } else {
                ("text.document", "Plain text")
            }
            return (icon, category, lines.first.map(String.init) ?? category,
                    lines.count > 1 ? String(lines[1]) : category)
        }
    }
}

private struct HistoryActionStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let dark = colorScheme == .dark
        let ink: Color = dark ? .white : .black
        let fill = Color(white: dark ? 0.20 : 0.97)

        configuration.label
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(ink.opacity(isEnabled ? 1 : 0.5))
            .padding(.horizontal, 10)
            .frame(minHeight: 24)
            .background(fill, in: Capsule())
            .overlay(Capsule().fill(ink.opacity(configuration.isPressed ? 0.15 : 0)))
            .contentShape(Capsule())
    }
}

extension ScanContent {
    var clipboardValue: NSPasteboardWriting & NSItemProviderWriting {
        switch self {
        case .website(let url): url as NSURL
        case .contacts, .text: formattedText(contactFieldSeparator: ", ") as NSString
        }
    }
}
