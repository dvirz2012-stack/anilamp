import CoreGraphics

struct TrackedObject {
    let id: Int
    var label: String
    var group: DetectionGroup
    var box: CGRect
    var trail: [CGPoint]
    var missedFrames: Int
    var age: Int
    var center: CGPoint { CGPoint(x: box.midX, y: box.midY) }
    var smoothedDistanceCm: Double?
}



