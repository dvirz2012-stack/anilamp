enum LightingMode {
    case idle
    case green
    case redEco
    case amber
    case softMiddle
}

struct LightingState: Equatable {
    let brightness: Int
    let mode: LightingMode
}

enum ModeDecider {
    static func decide(tracks: [TrackedObject]) -> LightingState {
        let hasAnimal = tracks.contains { $0.group == .animal }
        let hasPerson = tracks.contains { $0.group == .person }
        let hasVehicle = tracks.contains { $0.group == .vehicle }
        
        if hasAnimal && hasPerson {
            return LightingState(brightness: 30, mode: .softMiddle)
        }
        if hasVehicle {
            return LightingState(brightness: 60, mode: .amber)
        }
        if hasAnimal {
            return LightingState(brightness: 8, mode: .redEco)
        }
        if hasPerson {
            let humans = tracks.filter { $0.group == .person }
            let distances = humans.compactMap { $0.smoothedDistanceCm }
            guard let d = distances.min() else { return LightingState(brightness: 70, mode: .green)}
            
            switch ZoneGrid.calculateRow(for: d) {
                case .near: return LightingState(brightness: 100, mode: .green)
                case .mid: return LightingState(brightness: 70, mode: .green)
                case .far: return LightingState(brightness: 45, mode: .green)
            }
        }
        
        return LightingState(brightness: 15, mode: .idle)
        
    }
}

