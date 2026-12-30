import Foundation

final class LightingEngine {
    private(set) var shownBrightness: Double = 15
    private(set) var mode: LightingMode = .idle
    private var lastSeen: Date?
    static let rampStep: Double = 5.0
    static let holdSeconds: Double = 2.0
    
    init(startBrightness: Double = 15) { shownBrightness = startBrightness }
    
    func update(target: LightingState, now: Date) {
        let diff = Double(target.brightness) - shownBrightness
        let diffLim = min(max(diff, -Self.rampStep), Self.rampStep)
        
        shownBrightness += diffLim
    }
}

