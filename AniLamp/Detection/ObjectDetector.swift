import Vision
import CoreML

class ObjectDetector {
    
    private let lock = NSLock()
    private let request: VNCoreMLRequest
    private var isBusy = false
    private let inferenceQueue = DispatchQueue(label: "com.marsmonkeys.AniLamp.inference")
    var onDetections: (([Detection]) -> Void)?
    
    init() throws {
        let mlConfig = MLModelConfiguration()
        mlConfig.computeUnits = .all
        let coreML = try AniLampDetection(configuration: mlConfig)
        let visionModel = try VNCoreMLModel(for: coreML.model)
        let thresholds = try MLDictionaryFeatureProvider(dictionary: ["confidenceThreshold": 0.2, "iouThreshold": 0.45])
        visionModel.featureProvider = thresholds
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
            defer { self.lock.lock(); self.isBusy = false; self.lock.unlock() }
            let reqHandler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up, options: [:])
            try? reqHandler.perform([self.request])
            guard let observations = self.request.results as? [VNRecognizedObjectObservation] else { return }
            var found: [Detection] = []
            for obs in observations {
                guard let top = obs.labels.first else { continue }
                guard let group = LabelMap.createGroup(for: top.identifier) else { continue }
                if top.confidence < LabelMap.minConfidence(for: group) { continue }
                let b = obs.boundingBox
                
                let d = Detection(label: top.identifier, confidence: top.confidence, box: CGRect(x: b.origin.x, y: 1 - b.origin.y - b.height, width: b.width, height: b.height), group: group)
                print("[Detector] \(d.label) \(d.confidence) \(d.group) \(d.box)")
                found.append(d)
            }
            self.onDetections?(found)
        }
    }
}
