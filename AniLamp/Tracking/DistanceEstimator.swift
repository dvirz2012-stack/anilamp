import Foundation
enum DistanceEstimator {
    static let focalLengthPx: Double = 1228
    static let frameWidthPx: Double = 1280
    
    static func distanceCm(boxWidth: CGFloat, realWidthCm: Double) -> Double? {
        guard boxWidth > 0 else { return nil }
        let boxPx = boxWidth * frameWidthPx
        
        return focalLengthPx * realWidthCm / boxPx
    }
}

