import Testing
import CoreGraphics
@testable import AniLamp

@MainActor
struct ZoneGridTests {
    private static func makeTrack(group: DetectionGroup, distance: Double?, midX: CGFloat, label: String) -> TrackedObject {
        let rect = CGRect(x: midX - 0.05, y: 0.3, width: 0.1, height: 0.4)
        
        let t = TrackedObject(id: 0, label: label, group: group, box: rect, trail: [], missedFrames: 0, age: 0, smoothedDistanceCm: distance)
        
        return t
    }
    
    @Test(arguments: [(299.0, DepthRow.near), (300, .mid), (800, .mid), (801, .far)])
    func `row matches distance band`(distance: Double, expected: DepthRow) {
        #expect(ZoneGrid.calculateRow(for: distance) == expected)
    }
    
    @Test(arguments: [(CGFloat(0.32), Column.left), (0.33, .center), (0.659, .center), (0.66, .right)])
    func `column matches midX`(midX: CGFloat, expected: Column) {
        #expect(ZoneGrid.calculateColumn(for: midX) == expected)
    }
    
    @Test func `single person near/left in the grid is 1.`() {
        let tracks = [Self.makeTrack(group: .person, distance: 200, midX: 0.1, label: "person")]
        let grid = ZoneGrid.counts(for: tracks)
        
        #expect(grid[DepthRow.near.rawValue][Column.left.rawValue] == 1)
        #expect(grid.joined().reduce(0, +) == 1)
    }
    
    @Test func `single person far/center in the grid is 1.`() {
        let tracks = [Self.makeTrack(group: .person, distance: 1000, midX: 0.5, label: "person")]
        let grid = ZoneGrid.counts(for: tracks)
        
        #expect(grid[DepthRow.far.rawValue][Column.center.rawValue] == 1)
        #expect(grid.joined().reduce(0, +) == 1)
    }
    
    @Test func `animals are ignored, and counts result is 0.`() {
        let tracks = [Self.makeTrack(group: .animal, distance: 200, midX: 0.1, label: "dog")]
        let grid = ZoneGrid.counts(for: tracks)
        
        #expect(grid.joined().reduce(0, +) == 0)
    }
    
    @Test func `nil distance is skipped, and counts result is 0.`() {
        let tracks = [Self.makeTrack(group: .person, distance: nil, midX: 0.5, label: "person")]
        let grid = ZoneGrid.counts(for: tracks)
        
        #expect(grid.joined().reduce(0, +) == 0)
    }
    
    @Test func `same zone stacks for 2 people, and counts result is 2.`() {
        let tracks = [Self.makeTrack(group: .person, distance: 500, midX: 0.5, label: "person"), Self.makeTrack(group: .person, distance: 500, midX: 0.5, label: "person")]
        
        let grid = ZoneGrid.counts(for: tracks)
        
        #expect(grid[DepthRow.mid.rawValue][Column.center.rawValue] == 2)
        #expect(grid.joined().reduce(0, +) == 2)
    }
    
    @Test func `mixed scene counts only people with a distance.`() {
        let tracks = [
            Self.makeTrack(group: .person, distance: 500, midX: 0.5, label: "person"),
            Self.makeTrack(group: .person, distance: 200, midX: 0.1, label: "person"),
            Self.makeTrack(group: .person, distance: 801, midX: 0.7, label: "person"),
            Self.makeTrack(group: .person, distance: nil, midX: 0.2, label: "person"),
            Self.makeTrack(group: .vehicle, distance: 300, midX: 0.7, label: "car"),
            Self.makeTrack(group: .animal, distance: 700, midX: 0.2, label: "dog")
        ]
        
        let grid = ZoneGrid.counts(for: tracks)
        
        #expect(grid.joined().reduce(0, +) == 3)
    }
    
    @Test func `no tracks, and counts result is 0.`() {
        let grid = ZoneGrid.counts(for: [])
        
        #expect(grid.joined().reduce(0, +) == 0)
    }
}
