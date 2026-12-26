import CoreGraphics

enum ZoneGrid {
    static func calculateRow(for distanceCm: Double) -> DepthRow {
        switch distanceCm {
            case ..<300: .near
            case 300...800: .mid
            default: .far
        }
    }
    
    static func calculateColumn(for midX: CGFloat) -> Column {
        switch midX {
            case ..<0.33: .left
            case 0.33..<0.66: .center
            default: .right
        }
    }
    
    static func counts(for tracks: [TrackedObject]) -> [[Int]] {
        var grid = Array(repeating: Array(repeating: 0, count: 3), count: 3)
        for t in tracks where t.group == .person {
            guard let d = t.smoothedDistanceCm else { continue }
            let row = calculateRow(for: d)
            let col = calculateColumn(for: t.box.midX)
            grid[row.rawValue][col.rawValue] += 1
        }
        return grid
    }
}

