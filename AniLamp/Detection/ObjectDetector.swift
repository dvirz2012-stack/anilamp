import Vision
import CoreML

class ObjectDetector {
    
    private let request: VNCoreMLRequest
    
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
}
