import Vision
import CoreML

class ObjectDetector {
    
    private let lock = NSLock()
    private let request: VNCoreMLRequest
    private var isBusy = false
    private let inferenceQueue = DispatchQueue(label: "com.marsmonkeys.AniLamp.inference")
    
    init() throws {
        let mlConfig = MLModelConfiguration()
        mlConfig.computeUnits = .all
        let coreML = try AniLampDetection(configuration: mlConfig)
        let visionModel = try VNCoreMLModel(for: coreML.model)
        let visionRequest: VNCoreMLRequest = VNCoreMLRequest(model: visionModel)
        visionRequest.imageCropAndScaleOption = .scaleFill
        self.request = visionRequest
        print("[Detector] model loaded")
    }
    
    func detect(pixelBuffer: CVPixelBuffer) {
        lock.lock()
        if isBusy { lock.unlock(); return }
        
        isBusy = true
        lock.unlock()
        
        inferenceQueue.async { [weak self] in
            guard let self else { return }
            let reqHandler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up, options: [:])
            try? reqHandler.perform([self.request])
            print("[Detector] results: \(self.request.results?.count ?? 0)")
            self.lock.lock()
            self.isBusy = false
            self.lock.unlock()
        }
    }
}
