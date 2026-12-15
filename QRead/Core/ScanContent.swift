import Contacts
import Foundation

enum ScanContent {
    case website(URL)
    case contacts([CNContact])
    case text(String)

    init(_ payload: String) {
        let trimmed = payload.trimmingCharacters(in: .whitespacesAndNewlines)
        if let url = URL(string: trimmed),
           let scheme = url.scheme?.lowercased(),
           ["http", "https"].contains(scheme),
           let host = url.host, !host.isEmpty {
            self = .website(url)
        } else if trimmed.uppercased().hasPrefix("BEGIN:VCARD"),
                  let contacts = try? CNContactVCardSerialization.contacts(with: Data(trimmed.utf8)),
                  !contacts.isEmpty {
            self = .contacts(contacts)
        } else {
            self = .text(payload)
        }
    }

    func formattedText(contactFieldSeparator: String = "\n") -> String {
        switch self {
        case .website(let url):
            url.absoluteString
        case .text(let text):
            text
        case .contacts(let contacts):
            contacts.map { contact in
                let name = CNContactFormatter.string(from: contact, style: .fullName) ?? contact.organizationName
                let phones = contact.phoneNumbers.map { $0.value.stringValue }
                return ([name] + phones).filter { !$0.isEmpty }.joined(separator: contactFieldSeparator)
            }.joined(separator: "\n")
        }
    }
}
