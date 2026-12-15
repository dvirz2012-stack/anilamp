import CoreGraphics

extension CGRect {
    func iou(_ other: CGRect) -> CGFloat {
        let areaA = self.width * self.height
        let areaB = other.width * other.height
        let overlap = self.intersection(other)
        
        if overlap.isNull { return 0 }
        
        let overlapArea = overlap.width * overlap.height
        return overlapArea / (areaA + areaB - overlapArea)
    }
}

struct TrackedObject {
    let id: Int
    var label: String
    var group: DetectionGroup
    var box: CGRect
    var trail: [CGPoint]
    var missedFrames: Int
    var age: Int
    var center: CGPoint { CGPoint(x: box.midX, y: box.midY) }
}
