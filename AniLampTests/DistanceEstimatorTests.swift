import Testing
import Foundation
@testable import AniLamp


@MainActor
struct DistanceEstimatorTests {
    
    @Test func `distance is measured correctly.`() async throws {
        let boxWidth: Double = 0.2
        let realWidth: Double = 50
        
        let d = try #require(DistanceEstimator.distanceCm(boxWidth: boxWidth, realWidthCm: realWidth))
        #expect(abs(d - 239.84375) < 0.001)
    }
    
    @Test func `zero width returns nil.`() {
        let boxWidth: Double = 0
        let realWidth: Double = 50.2
        
        #expect(DistanceEstimator.distanceCm(boxWidth: boxWidth, realWidthCm: realWidth) == nil)
    }
}
