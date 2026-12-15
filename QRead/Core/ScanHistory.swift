import Foundation

// Keep the original JSON schema and derive parsed content as needed.
struct HistoryItem: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let dateScanned: Date
    let payload: String

    init(_ payload: String) {
        id = UUID()
        dateScanned = Date()
        self.payload = payload
    }
}

actor ScanHistory {
    private let file: URL
    private var items: [HistoryItem]?

    init(file: URL = URL.documentsDirectory.appending(path: "QRCodeHistory.json")) {
        self.file = file
    }

    func load() throws -> [HistoryItem] {
        if let items { return items }
        do {
            let data = try Data(contentsOf: file)
            let decoded = try JSONDecoder().decode([HistoryItem].self, from: data)
            items = decoded
            return decoded
        } catch CocoaError.fileReadNoSuchFile {
            items = []
            return []
        }
    }

    func record(_ payload: String) throws -> [HistoryItem] {
        var current = try load()
        guard !current.contains(where: { $0.payload == payload }) else { return current }
        current.insert(HistoryItem(payload), at: 0)
        return try save(current)
    }

    func remove(_ id: UUID) throws -> [HistoryItem] {
        var current = try load()
        guard let index = current.firstIndex(where: { $0.id == id }) else { return current }
        current.remove(at: index)
        return try save(current)
    }

    private func save(_ updated: [HistoryItem]) throws -> [HistoryItem] {
        let data = try JSONEncoder().encode(updated)
        try data.write(to: file, options: .atomic)
        items = updated
        return updated
    }
}
