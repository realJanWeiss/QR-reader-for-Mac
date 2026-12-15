import Vision

/// Process frames serially. A code must leave the frame before it can fire again.
struct QRDetector {
    private let request = VNDetectBarcodesRequest()
    private var lastPayload: String?

    init() {
        request.symbologies = [.qr]
    }

    mutating func detect(in frame: VNImageRequestHandler) throws -> String? {
        try frame.perform([request])
        let payload = request.results?.first?.payloadStringValue
        defer { lastPayload = payload }
        return payload == lastPayload ? nil : payload
    }
}
