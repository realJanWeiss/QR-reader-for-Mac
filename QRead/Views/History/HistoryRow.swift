import SwiftUI

struct HistoryRow: View {
    let item: HistoryItem
    private let content: ScanContent
    let remove: () -> Void
    @State private var isHovered = false

    init(item: HistoryItem, remove: @escaping () -> Void) {
        self.item = item
        self.content = ScanContent(item.payload)
        self.remove = remove
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: category.icon)
                .font(.title)
                .frame(width: 28)
                .foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(category.title).font(.headline)
                    Spacer()
                    Text("Scanned").foregroundStyle(.secondary)
                    Text(item.dateScanned, format: .dateTime.month().day().year().hour().minute())
                }
                .font(.caption)
                Text(content.formattedText()).textSelection(.enabled)
                HStack {
                    Spacer()
                    switch content {
                    case .website(let url):
                        Link("Open", destination: url).buttonStyle(.bordered)
                    case .contacts:
                        SaveContactsButton(vCard: item.payload)
                    case .text:
                        EmptyView()
                    }
                    Button("Copy") { copy() }
                }
            }
        }
        .padding()
        .background {
            RoundedRectangle(cornerRadius: 12)
                .fill(.background)
                .shadow(radius: 5)
        }
        .overlay(alignment: .topLeading) {
            if isHovered {
                DeleteButtonBubble(onRemove: remove)
                    .padding(-6)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) { isHovered = hovering }
        }
        .accessibilityAction(named: "Delete", remove)
    }

    private var category: (title: String, icon: String) {
        switch content {
        case .contacts: ("Contact", "person.crop.circle")
        case .website: ("Website", "link")
        case .text: ("Plain text", "text.document")
        }
    }

    private func copy() {
        let board = NSPasteboard.general
        board.clearContents()
        switch content {
        case .website(let url):
            board.writeObjects([url as NSURL])
        case .text(let text):
            board.setString(text, forType: .string)
        case .contacts:
            board.setString(content.formattedText(contactFieldSeparator: ", "), forType: .string)
        }
    }
}
