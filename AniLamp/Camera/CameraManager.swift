import AVFoundation
import Combine

final class CameraManager: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    
    let captureSession = AVCaptureSession()
    let lightingEngine = LightingEngine()
    
    private let detector = try? ObjectDetector()
    private var tracker = ObjectTracker()
    private let videoQueue = DispatchQueue(label: "com.marsmonkeys.AniLamp.frames")
    private let sessionQueue = DispatchQueue(label: "com.marsmonkeys.AniLamp")
    private let videoOutput = AVCaptureVideoDataOutput()
    private var isConfigured = false
    private var frameCount = 0
    
    @Published var isPermissionDenied = false
    @Published var detections: [Detection] = []
    @Published var tracks: [TrackedObject] = []
    
    var isAuthorized: Bool {
        get async {
            let status = AVCaptureDevice.authorizationStatus(for: .video)
            var isAuthorized = status == .authorized
            
            if status == .notDetermined {
                isAuthorized = await AVCaptureDevice.requestAccess(for: .video)
            }
            
            return isAuthorized
            
        }
    }
    
    override init() {
        super.init()
        detector?.onDetections = { [weak self] dets in
            DispatchQueue.main.async {
                guard let self else { return }
                self.detections = dets
                self.tracks = self.tracker.update(with: dets)
                let state = ModeDecider.decide(tracks: self.tracks)
                self.lightingEngine.update(target: state, now: Date())
            }
        }
    }
        
    func setUpCaptureSession() async {
        guard await isAuthorized else {
            await MainActor.run {
                self.isPermissionDenied = true
            }
            print("[Camera] Permission denied")
            return
        }
        
        await withCheckedContinuation { continuation in
            sessionQueue.async { [weak self] in
                self?.configureSession()
                continuation.resume()
            }
        }
        

    }
    
    private func configureSession() {
        guard !isConfigured else {
            return
        }
        
        captureSession.beginConfiguration()
        defer { captureSession.commitConfiguration() }
        
        captureSession.sessionPreset = .hd1280x720
        
        guard let videoDevice = AVCaptureDevice.default(for: .video),
              let videoInput = try? AVCaptureDeviceInput(device: videoDevice),
              captureSession.canAddInput(videoInput) else {
            print("[Camera] Can't add input")
            return
        }
        
        captureSession.addInput(videoInput)
        // TODO: measure webcam FOV (Phase 4)

        
        guard captureSession.canAddOutput(videoOutput) else {
            print("[Camera] Can't add output")
            return
        }
        
        videoOutput.setSampleBufferDelegate(self, queue: videoQueue)
        
        captureSession.addOutput(videoOutput)
        videoOutput.alwaysDiscardsLateVideoFrames = true
        if let connection = videoOutput.connection(with: .video) {
            if connection.isVideoMirroringSupported {
                connection.automaticallyAdjustsVideoMirroring = false
                connection.isVideoMirrored = false
            }
        }
        
        
        isConfigured = true
    }
    
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        detector?.detect(pixelBuffer: pixelBuffer)
        frameCount += 1
        // if frameCount % 30 == 0 {
            // print("[Camera] frame: \(frameCount)")
        // }
    }
    
    func startSession() {
        sessionQueue.async { [weak self] in
            guard let self, self.isConfigured, !self.captureSession.isRunning else { return }
            self.captureSession.startRunning()
        }
    }
    
    func stopSession() {
        sessionQueue.async { [weak self] in
            guard let self, self.captureSession.isRunning else { return }
            self.captureSession.stopRunning()
        }
    }
}
