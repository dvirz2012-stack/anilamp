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
}
