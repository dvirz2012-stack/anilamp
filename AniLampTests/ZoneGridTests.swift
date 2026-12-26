import Testing
import CoreGraphics
@testable import AniLamp

@MainActor
struct ZoneGridTests {
    @Test(arguments: [(299.0, DepthRow.near), (300, .mid), (800, .mid), (801, .far)])
    func `row matches distance band`(distance: Double, expected: DepthRow) {
        #expect(ZoneGrid.calculateRow(for: distance) == expected)
    }
    
    @Test(arguments: [(CGFloat(0.32), Column.left), (0.33, .center), (0.659, .center), (0.66, .right)])
    func `column matches midX`(midX: CGFloat, expected: Column) {
        #expect(ZoneGrid.calculateColumn(for: midX) == expected)
    }
}
