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
    
    @Test func `the nearest person wins.`() {
        let tracks: [TrackedObject] = [
            TestHelpers.makeTrack(group: .person, distance: 1000, midX: 0.5, label: "person"),
            TestHelpers.makeTrack(group: .person, distance: 500, midX: 0.6, label: "person"),
            TestHelpers.makeTrack(group: .person, distance: 200, midX: 0.2, label: "person")
        ]
        
        #expect(ModeDecider.decide(tracks: tracks) == LightingState(brightness: 100, mode: .green))
    }
    
    @Test(arguments: [([DetectionGroup.animal], LightingState(brightness: 8, mode: .redEco)), ([.vehicle], LightingState(brightness: 60, mode: .amber)), ([.animal, .person], LightingState(brightness: 30, mode: .softMiddle))]) func `lighting for animals + vehicles + animals & people measured correctly.`(groups: [DetectionGroup], expected: LightingState) {
        let tracks = groups.map { TestHelpers.makeTrack(group: $0, distance: 500, midX: 0.5, label: "x") }
        #expect(ModeDecider.decide(tracks: tracks) == expected)
    }
    
    @Test func `shown brightness starts at 15.`() {
        let engine = LightingEngine()
        
        #expect(engine.shownBrightness == 15)
    }
    
    @Test func `one step up each update.`() {
        let engine = LightingEngine()
        
        engine.update(target: LightingState(brightness: 100, mode: .green), now: Date.now)
        
        #expect(engine.shownBrightness == 20)
    }
}
