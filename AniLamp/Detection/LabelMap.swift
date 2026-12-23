enum DetectionGroup {
    case animal
    case vehicle
    case person
}

enum LabelMap {
    static let typicalPersonHeight: Double = 170
    static let animals: Set<String> = ["bird", "cat",  "cow", "elephant", "sheep", "bear", "zebra", "giraffe", "dog", "horse", "turtle"]
    static let vehicles: Set<String> = ["car", "truck", "motorbike", "bus", "bicycle"]
    
    static func createGroup(for label: String) -> DetectionGroup? {
        
        if animals.contains(label) { return .animal }
        if vehicles.contains(label) { return .vehicle }
        if label == "person" { return .person }
        
        return nil
    }
    
    static func minConfidence(for group: DetectionGroup) -> Float {
        switch group {
            case .animal: 0.2
            case .person: 0.45
            case .vehicle: 0.45
        }
    }
    
    static func typicalWidthCm(for group: DetectionGroup) -> Double {
        switch group {
            case .animal: 40
            case .person:  45
            case .vehicle: 180
        }
    }
}

