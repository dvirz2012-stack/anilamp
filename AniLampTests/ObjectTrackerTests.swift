import Testing
import CoreGraphics
@testable import AniLamp

@MainActor struct ObjectTrackerTests {
    @Test func `moves a little, keeps its ID.`() async throws {
        let tracker = ObjectTracker()
        let d = Detection(label: "person", confidence: 1.0, box: CGRect(x: 0.40, y: 0.40, width: 0.2, height: 0.4), group: .person)
        let first = tracker.update(with: [d])
        let d2 = Detection(label: "person", confidence: 1.0, box: CGRect(x: 0.42, y: 0.40, width: 0.2, height: 0.4), group: .person)
        let second = tracker.update(with: [d2])
        
        #expect(first.count == 1)
        #expect(second.count == 1)
        #expect(first.first?.id == second.first?.id)
    }
    
    @Test func `disappears for 20 frames, gets dropped.`() async throws {
        let tracker = ObjectTracker()
        var res: [TrackedObject] = []
        let d = Detection(label: "person", confidence: 1.0, box: CGRect(x: 0.40, y: 0.40, width: 0.2, height: 0.4), group: .person)
        let first = tracker.update(with: [d])
        #expect(first.count == 1)
        
        for _ in 0..<20 { res = tracker.update(with: []) }
        
        #expect(res.isEmpty)
    }
    
    @Test func `feeding a person box 40 updates, trail gets capped.`() async throws {
        let tracker = ObjectTracker()
        var res: [TrackedObject] = []
        var d = Detection(label: "person", confidence: 0.8, box: CGRect(x: 0.40, y: 0.40, width: 0.2, height: 0.4) , group: .person)
        for i in 0..<40 {
            res = tracker.update(with: [d])
            d.box.origin.x = 0.40 + Double(i) * 0.001
        }
        
        #expect(res.count == 1)
        #expect(res.first!.trail.count == tracker.maxTrails)
    }
}
