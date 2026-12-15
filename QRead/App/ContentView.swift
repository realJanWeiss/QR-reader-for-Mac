import SwiftUI

struct ContentView: View {
    @State private var model = ScannerModel()
    @State private var attempt = 0
    private let historyWidth: CGFloat = 350
    private let panelInset: CGFloat = 14

    var body: some View {
        ZStack(alignment: .topTrailing) {
            camera
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            HistoryView(items: model.items) { id in
                Task { await model.remove(id) }
            }
            .frame(width: historyWidth)
            .padding(panelInset)
        }
        .frame(minWidth: 680, minHeight: 400)
        .task(id: attempt) { await model.run() }
        .alert("History unavailable", isPresented: Binding(
            get: { model.historyError != nil },
            set: { if !$0 { model.historyError = nil } }
        )) {
            Button("OK") {}
        } message: {
            Text(model.historyError ?? "")
        }
    }

    @ViewBuilder private var camera: some View {
        switch model.phase {
        case .starting:
            ProgressView()
        case .scanning(let scanner):
            CameraPreviewView(session: scanner.previewSession)
        case .unavailable(let message):
            VStack {
                Text(message)
                Button("Try Again") { attempt += 1 }
            }
            .padding()
            .padding(.trailing, historyWidth + panelInset)
        }
    }
}
