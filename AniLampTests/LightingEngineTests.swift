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
        let now = Date(timeIntervalSince1970: 0)
        
        engine.update(target: LightingState(brightness: 100, mode: .green), now: now)
        
        #expect(engine.shownBrightness == 20)
    }
    
    @Test func `update reaches target exactly.`() {
        let engine = LightingEngine(startBrightness: 45)
        let now = Date(timeIntervalSince1970: 0)

        for _ in 0..<20 {
            engine.update(target: LightingState(brightness: 100, mode: .green), now: now)
        }
        
        #expect(engine.shownBrightness == 100)
    }
    
    @Test func `update ramps down correctly.`() {
        let engine = LightingEngine(startBrightness: 100)
        let now = Date(timeIntervalSince1970: 0)
        
        for _ in 0..<20 {
            engine.update(target: LightingState(brightness: 45, mode: .green), now: now)
        }
        
        #expect(engine.shownBrightness == 45)
    }
    
    @Test func `small target, no overshooting.`() {
        let engine = LightingEngine(startBrightness: 45)
        let now = Date(timeIntervalSince1970: 0)
        
        engine.update(target: LightingState(brightness: 47, mode: .green), now: now)
        
        #expect(engine.shownBrightness == 47)
    }
    
    @Test func `already at target, 1 update.`() {
        let engine = LightingEngine(startBrightness: 45)
        let now = Date(timeIntervalSince1970: 0)
        
        engine.update(target: LightingState(brightness: 45, mode: .green), now: now)
        
        #expect(engine.shownBrightness == 45)
    }
    
    @Test func `fresh engine, idle stays idle.`() {
        let engine = LightingEngine(startBrightness: 15)
        let now = Date(timeIntervalSince1970: 0)

        engine.update(target: LightingState(brightness: 15, mode: .idle), now: now)
        
        #expect(engine.shownBrightness == 15)
        #expect(engine.mode == .idle)
    }
    
    @Test(arguments: [(1.9, LightingMode.green), (2.1, LightingMode.idle)])
    func `idle holds until 2 seconds pass.`(seconds: Double, expected: LightingMode) {
        let engine = LightingEngine(startBrightness: 15)
        let now = Date(timeIntervalSince1970: 0)
        
        engine.update(target: LightingState(brightness: 100, mode: .green), now: now)
        engine.update(target: LightingState(brightness: 15, mode: .idle), now: now.addingTimeInterval(seconds))
        
        #expect(engine.mode == expected)
        
    }
    
    @Test func `object seen again during the hold, 2 s countdown starts again.`() {
        let engine = LightingEngine(startBrightness: 15)
        let t0 = Date(timeIntervalSince1970: 0)
        let t1 = t0.addingTimeInterval(1.5)
        let t2 = t0.addingTimeInterval(3.0)
        let t3 = t0.addingTimeInterval(3.6)
        engine.update(target: LightingState(brightness: 100, mode: .green), now: t0)
    
        engine.update(target: LightingState(brightness: 100, mode: .green), now: t1)
        
        engine.update(target: LightingState(brightness: 15, mode: .idle), now: t2)
        
        #expect(engine.mode == .green)
        
        engine.update(target: LightingState(brightness: 15, mode: .idle), now: t3)
        
        #expect(engine.mode == .idle)
    }
    
    @Test func `updates brightness correctly during hold.`() {
        let engine = LightingEngine(startBrightness: 15)
        let t0 = Date(timeIntervalSince1970: 0)
        let t1 = t0.addingTimeInterval(1.0)
        
        engine.update(target: LightingState(brightness: 100, mode: .green), now: t0)
        #expect(engine.shownBrightness == 20)
        
        engine.update(target: LightingState(brightness: 15, mode: .idle), now: t1)
        #expect(engine.shownBrightness == 25)
        #expect(engine.mode == .green)
    }
}
