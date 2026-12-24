import Foundation
import CoreGraphics
enum DistanceEstimator {
    static let focalLengthPx: Double = 1228
    static let frameWidthPx: Double = 1280
    static let frameHeightPx: Double = 720
    static let smoothingAlpha: Double = 0.3
    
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
    
    static func distanceCm(for box: CGRect, group: DetectionGroup) -> Double? {
        if group == .person && box.minY > 0.02 && box.maxY < 0.98 {
            return distanceCm(boxHeight: box.height, realHeightCm: LabelMap.typicalPersonHeight)
        }
        return distanceCm(boxWidth: box.width, realWidthCm: LabelMap.typicalWidthCm(for: group))
    }
    
    static func smoothed(previous: Double?, new: Double?) -> Double? {
        guard let new else { return previous }
        guard let previous else { return new }
        
            return smoothingAlpha * new + (1 - smoothingAlpha) * previous
    }
}

