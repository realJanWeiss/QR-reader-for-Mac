import SwiftUI

struct HistoryView: View {
    let items: [HistoryItem]
    let remove: (UUID) -> Void
    @State private var query = ""

    private var results: [HistoryItem] {
        guard !query.isEmpty else { return items }
        return items.filter { item in
            item.payload.localizedCaseInsensitiveContains(query)
                || ScanContent(item.payload).formattedText().localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text("QR Code History")
                .font(.headline)
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.5), radius: 3, y: 2)
                .padding(.horizontal)
            TextField("Search history", text: $query)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(results) { item in
                        HistoryRow(item: item) {
                            remove(item.id)
                        }
                    }
                }
                .padding(8)
            }
        }
        .padding(.top)
    }
}
