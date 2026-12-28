enum LightingMode {
    case idle
    case green
    case redEco
    case amber
    case softMiddle
}

struct LightingState {
    let brightness: Int
    let mode: LightingMode
}

enum ModeDecider {
    static func decide(tracks: [TrackedObject]) -> LightingMode {
        let hasAnimal = tracks.contains { $0.group == .animal }
        let hasPerson = tracks.contains { $0.group == .person }
        let hasVehicle = tracks.contains { $0.group == .vehicle }
        
        if hasAnimal && hasPerson { return .softMiddle }
        if hasVehicle { return .amber }
        if hasAnimal { return .redEco }
        if hasPerson { return .green }
        
        return .idle
        
    }
}

