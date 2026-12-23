import Foundation
enum DistanceEstimator {
    static let focalLengthPx: Double = 1228
    static let frameWidthPx: Double = 1280
    static let frameHeightPx: Double = 720
    
    static func distanceCm(boxWidth: CGFloat, realWidthCm: Double) -> Double? {
        guard boxWidth > 0 else { return nil }
        let boxPx = boxWidth * frameWidthPx
        
        return focalLengthPx * realWidthCm / boxPx
    }
    
    static func distanceCm(boxHeight: CGFloat, realHeightCm: Double) -> Double? {
        guard boxHeight > 0 else { return nil }
        let boxPx = boxHeight * frameHeightPx
        
        return focalLengthPx * realHeightCm / boxPx
    }
}

