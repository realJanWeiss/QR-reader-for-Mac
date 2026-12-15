import Contacts
import SwiftUI

struct SaveContactsButton: View {
    let vCard: String
    @State private var isSaving = false
    @State private var message = ""
    @State private var showResult = false

    var body: some View {
        Button("Save") {
            isSaving = true
            Task {
                do {
                    try await ContactWriter.save(vCard)
                    message = "Saved to Contacts."
                } catch {
                    message = error.localizedDescription
                }
                isSaving = false
                showResult = true
            }
        }
        .disabled(isSaving)
        .alert("Contacts", isPresented: $showResult) {
            Button("OK") {}
        } message: {
            Text(message)
        }
    }
}

private enum ContactWriter {
    static func save(_ vCard: String) async throws {
        guard case .contacts(let contacts) = ScanContent(vCard) else {
            throw CNError(.validationTypeMismatch)
        }
        let store = CNContactStore()
        guard try await store.requestAccess(for: .contacts) else {
            throw CNError(.authorizationDenied)
        }
        let request = CNSaveRequest()
        for contact in contacts {
            guard let copy = contact.mutableCopy() as? CNMutableContact else {
                throw CNError(.validationTypeMismatch)
            }
            request.add(copy, toContainerWithIdentifier: nil)
        }
        try store.execute(request)
    }
}
