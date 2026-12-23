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
    
    @Test func `height is measured correctly.`() async throws {
        let boxHeight: Double = 0.5
        
        let d = try #require(DistanceEstimator.distanceCm(boxHeight: boxHeight, realHeightCm: 170))
        #expect(abs(d - 579.89) < 0.01)
    }
    
    @Test func `zero height returns nil.`() async throws {
        let boxHeight: Double = 0
        
        #expect(DistanceEstimator.distanceCm(boxHeight: boxHeight, realHeightCm: 170) == nil)
    }
}
