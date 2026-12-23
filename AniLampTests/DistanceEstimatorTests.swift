import Testing
import Foundation
@testable import AniLamp
import CoreGraphics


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
    
    @Test func `distanceCm is calculated correctly for .person.`() async throws {
        let rect = CGRect(x: 0.2, y: 0.1, width: 0.3, height: 0.5)
        
        let d = try #require(DistanceEstimator.distanceCm(for: rect, group: .person))
        #expect(abs(d - 579.89) < 0.01)
    }
    
    @Test func `clipped person falls back to width.`() throws {
        let rect = CGRect(x: 0.2, y: 0.0, width: 0.3, height: 0.9)
        let d = try #require(DistanceEstimator.distanceCm(for: rect, group: .person))
        let expected = try #require(DistanceEstimator.distanceCm(boxWidth: 0.3, realWidthCm: 45))
        #expect(abs(d - expected) < 0.01)
    }
    
    @Test func `distanceCm is calculated correctly for .animal.`() async throws {
        let rect = CGRect(x: 0.2, y: 0.1, width: 0.3, height: 0.5)
        
        let d = try #require(DistanceEstimator.distanceCm(for: rect, group: .animal))
        let expected = try #require(DistanceEstimator.distanceCm(boxWidth: 0.3, realWidthCm: LabelMap.typicalWidthCm(for: .animal)))
        #expect(abs(d - expected) < 0.01)
    }
    
    @Test func `distanceCm is calculated correctly for .vehicle.`() async throws {
        let rect = CGRect(x: 0.2, y: 0.1, width: 0.3, height: 0.5)
        
        let d = try #require(DistanceEstimator.distanceCm(for: rect, group: .vehicle))
        let expected = try #require(DistanceEstimator.distanceCm(boxWidth: 0.3, realWidthCm: LabelMap.typicalWidthCm(for: .vehicle)))
        #expect(abs(d - expected) < 0.01)
    }
}
