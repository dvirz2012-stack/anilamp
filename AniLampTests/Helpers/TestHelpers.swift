@testable import AniLamp
import CoreGraphics

struct TestHelpers {
    static func makeTrack(group: DetectionGroup, distance: Double?, midX: CGFloat, label: String) -> TrackedObject {
        let rect = CGRect(x: midX - 0.05, y: 0.3, width: 0.1, height: 0.4)
        
        let t = TrackedObject(id: 0, label: label, group: group, box: rect, trail: [], missedFrames: 0, age: 0, smoothedDistanceCm: distance)
        
        return t
    }
}
