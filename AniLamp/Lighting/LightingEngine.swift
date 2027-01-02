import Foundation

@Observable
final class LightingEngine {
    private(set) var shownBrightness: Double = 15
    private(set) var mode: LightingMode = .idle
    private var lastSeen: Date?
    private var lastTarget: LightingState?
    static let rampStep: Double = 5.0
    static let holdSeconds: Double = 2.0
    
    init(startBrightness: Double = 15) { shownBrightness = startBrightness }
    
    func update(target: LightingState, now: Date) {
        if target.mode != .idle {
            lastTarget = target
            lastSeen = now
        }
        let effective: LightingState
        
        if let lastSeen, let lastTarget, target.mode == .idle, now.timeIntervalSince(lastSeen) < Self.holdSeconds {
            effective = lastTarget
        } else {
            effective = target
        }
        let diff = Double(effective.brightness) - shownBrightness
        let diffLim = min(max(diff, -Self.rampStep), Self.rampStep)
        mode = effective.mode
        shownBrightness += diffLim
    }
}
