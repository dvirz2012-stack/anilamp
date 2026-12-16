import CoreGraphics
extension CGRect {
    func iou(_ other: CGRect) -> CGFloat {
        let areaA = self.width * self.height
        let areaB = other.width * other.height
        let overlap = self.intersection(other)
        
        if overlap.isNull { return 0 }

        let overlapArea = overlap.width * overlap.height
        let union = areaA + areaB - overlapArea
        
        return union > 0 ? overlapArea / union : 0
    }
}
