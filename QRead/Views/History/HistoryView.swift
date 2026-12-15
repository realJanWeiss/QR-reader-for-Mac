import SwiftUI

struct HistoryView: View {
    let items: [HistoryItem]
    let remove: (UUID) -> Void
    @State private var isScrolled = false
    @State private var query = ""
    @State private var selection: HistoryItem.ID?
    @Environment(\.openURL) private var openURL
    @Environment(\.calendar) private var calendar

    private var results: [HistoryItem] {
        guard !query.isEmpty else { return items }
        return items.filter { item in
            item.payload.localizedCaseInsensitiveContains(query)
                || ScanContent(item.payload).formattedText().localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        let matches = results
        let days = Dictionary(grouping: matches) { calendar.startOfDay(for: $0.dateScanned) }
        let selected = matches.first { $0.id == selection }
        let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)

        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                Text("History")
                    .font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)
                HistorySearchField(text: $query)
                    .frame(height: 26)
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 8)

            List(selection: $selection) {
                ForEach(days.keys.sorted(by: >), id: \.self) { day in
                    Text(dayTitle(day))
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)
                        .accessibilityAddTraits(.isHeader)
                        .selectionDisabled()
                        .listRowSeparator(.hidden)
                        .padding(.top, 4)

                    ForEach(days[day] ?? []) { item in
                        HistoryRow(item: item, isSelected: selection == item.id) {
                            remove(item.id)
                        }
                        .tag(item.id)
                    }
                }
            }
            .listStyle(.inset)
            .scrollContentBackground(.hidden)
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top > 1
            } action: { _, scrolled in
                isScrolled = scrolled
            }
            .mask {
                VStack(spacing: 0) {
                    LinearGradient(colors: [isScrolled ? .clear : .black, .black],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(height: 18)
                    Color.black
                }
            }
            .onDeleteCommand {
                if let selected { remove(selected.id) }
            }
            .onCopyCommand {
                guard let selected else { return [] }
                return [NSItemProvider(object: ScanContent(selected.payload).clipboardValue)]
            }
            .onKeyPress(.return) {
                guard let selected, case .website(let url) = ScanContent(selected.payload) else {
                    return .ignored
                }
                openURL(url)
                return .handled
            }
            .onChange(of: selected?.id) {
                if selected == nil { selection = nil }
            }
            .overlay {
                if items.isEmpty {
                    ContentUnavailableView("No Scans Yet", systemImage: "qrcode.viewfinder",
                        description: Text("Point the camera at a QR code to add it here."))
                } else if matches.isEmpty {
                    ContentUnavailableView.search(text: query)
                }
            }
        }
        .clipShape(shape)
        .glassEffect(.regular, in: shape)
    }

    private func dayTitle(_ date: Date) -> String {
        if calendar.isDateInToday(date) { return "Today" }
        if calendar.isDateInYesterday(date) { return "Yesterday" }
        return date.formatted(date: .abbreviated, time: .omitted)
    }
}

private struct HistorySearchField: NSViewRepresentable {
    @Binding var text: String

    func makeNSView(context: Context) -> NSSearchField {
        let field = NSSearchField()
        field.placeholderString = "Search history"
        field.delegate = context.coordinator
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return field
    }

    func updateNSView(_ field: NSSearchField, context: Context) {
        if field.stringValue != text { field.stringValue = text }
    }

    func makeCoordinator() -> Coordinator { Coordinator(text: $text) }

    final class Coordinator: NSObject, NSSearchFieldDelegate {
        let text: Binding<String>

        init(text: Binding<String>) { self.text = text }

        func controlTextDidChange(_ notification: Notification) {
            guard let field = notification.object as? NSSearchField else { return }
            text.wrappedValue = field.stringValue
        }
    }
}
