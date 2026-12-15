import CoreGraphics

struct Detection {
    let label: String
    let confidence: Float
    let box: CGRect
    let group: DetectionGroup
}

