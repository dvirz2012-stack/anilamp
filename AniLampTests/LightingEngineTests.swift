import Testing
import CoreGraphics
@testable import AniLamp
import Foundation

@MainActor
struct LightingEngineTests {
    @Test func `no tracks gives .idle, 15 percent brightness.`() {
        let tracks: [TrackedObject] = []

        #expect(ModeDecider.decide(tracks: tracks) == LightingState(brightness: 15, mode: .idle))
    }
    
    @Test(arguments: [(200.0, LightingState(brightness: 100, mode: .green)), (500.0, LightingState(brightness: 70, mode: .green)), (1000.0, LightingState(brightness: 45, mode: .green))]) func `lighting measured correctly by rows.`(distanceCm: Double, lightingState: LightingState) {
        let track = TestHelpers.makeTrack(group: .person, distance: distanceCm, midX: 0.5, label: "person")
        #expect(ModeDecider.decide(tracks: [track]) == lightingState)
    }
    
    @Test func `one person with no distance gives green, 70.`() {
        let tracks: [TrackedObject] = [           TestHelpers.makeTrack(group: .person, distance: nil, midX: 0.5, label: "person")]
        
        #expect(ModeDecider.decide(tracks: tracks) == LightingState(brightness: 70, mode: .green))
    }
}
