import CoreGraphics

struct Detection {
    let label: String
    let confidence: Float
    var box: CGRect
    let group: DetectionGroup
}

