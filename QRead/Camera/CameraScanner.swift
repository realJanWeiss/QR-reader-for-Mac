import AVFoundation
import OSLog
import Vision

// One instance per preview. All capture mutations and delegate callbacks run on
// the same serial queue. Only the preview layer uses the session on the main actor.
final class CameraScanner: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {
    private let logger = Logger(subsystem: "at.ac.fhstp.it241509.QRead", category: "CameraScanner")
    private let queue = DispatchQueue(label: "QRead.capture", qos: .userInitiated)
    private let session = AVCaptureSession()
    private let stream = AsyncThrowingStream<String, Error>.makeStream()
    private var lastFrame = ContinuousClock.now - .seconds(1)
    private var detector = QRDetector()

    @MainActor var previewSession: AVCaptureSession { session }

    func start() -> AsyncThrowingStream<String, Error> {
        queue.async { [self] in
            do {
                try configure()
                session.startRunning()
                if !session.isRunning { throw CameraError.unavailable }
            } catch {
                stream.continuation.finish(throwing: error)
            }
        }
        return stream.stream
    }

    func stop() {
        queue.async { [self] in
            session.stopRunning()
            stream.continuation.finish()
        }
    }

    private func configure() throws {
        guard let device = AVCaptureDevice.default(for: .video) else {
            throw CameraError.unavailable
        }
        let input = try AVCaptureDeviceInput(device: device)
        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: queue)

        session.beginConfiguration()
        defer { session.commitConfiguration() }
        guard session.canAddInput(input) else { throw CameraError.unavailable }
        session.addInput(input)
        guard session.canAddOutput(output) else { throw CameraError.unavailable }
        session.addOutput(output)
    }

    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        let now = ContinuousClock.now
        guard now - lastFrame >= .milliseconds(500),
              let image = sampleBuffer.imageBuffer else { return }
        lastFrame = now

        do {
            if let payload = try detector.detect(in: VNImageRequestHandler(cvPixelBuffer: image)) {
                stream.continuation.yield(payload)
            }
        } catch {
            logger.error("QR detection failed for a frame: \(error.localizedDescription)")
        }
    }
}

enum CameraError: LocalizedError {
    case unavailable

    var errorDescription: String? { "Unable to start the camera." }
}
