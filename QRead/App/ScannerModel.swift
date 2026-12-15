import AVFoundation
import Observation

@MainActor
@Observable
final class ScannerModel {
    enum Phase {
        case starting
        case scanning(CameraScanner)
        case unavailable(String)
    }

    private let history = ScanHistory()
    private(set) var phase: Phase = .starting
    private(set) var items: [HistoryItem] = []
    var historyError: String?

    func remove(_ id: UUID) async {
        do {
            items = try await history.remove(id)
        } catch {
            historyError = error.localizedDescription
        }
    }

    func run() async {
        phase = .starting
        do {
            items = try await history.load()
        } catch {
            phase = .unavailable("Could not read scan history. Your file has been left untouched.")
            historyError = error.localizedDescription
            return
        }

        guard !Task.isCancelled else { return }
        let granted = await AVCaptureDevice.requestAccess(for: .video)
        guard !Task.isCancelled else { return }
        guard granted else {
            phase = .unavailable("Allow camera access in System Settings to scan QR codes.")
            return
        }

        let camera = CameraScanner()
        phase = .scanning(camera)
        defer { camera.stop() }
        do {
            for try await payload in camera.start() {
                do {
                    items = try await history.record(payload)
                } catch {
                    historyError = error.localizedDescription
                }
            }
            if case .scanning(let current) = phase, current === camera {
                phase = .starting
            }
        } catch {
            if !Task.isCancelled { phase = .unavailable(error.localizedDescription) }
        }
    }
}
