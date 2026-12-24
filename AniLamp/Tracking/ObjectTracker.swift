import CoreGraphics

final class ObjectTracker {
    private var tracks: [TrackedObject] = []
    private var nextID: Int = 1
    private let maxMissed: Int = 15
    let maxTrails: Int = 30
    
    func update(with detections: [Detection]) -> [TrackedObject] {
        var pairs: [(t: Int, d: Int, score: CGFloat)] = []
        for t in tracks.indices {
            for d in detections.indices {
                if tracks[t].group != detections[d].group { continue }
                

                let iou = tracks[t].box.iou(detections[d].box)
                let dc = detections[d].box
                
                let dist = hypot(tracks[t].center.x - dc.midX, tracks[t].center.y - dc.midY)
                if iou < 0.25 && dist > 0.12 { continue }
                let score = iou + 0.5 * (1 - dist / 0.12)
                pairs.append((t, d, score))
            }
        }
        pairs.sort { $0.score > $1.score }
        var usedT = Set<Int>()
        var usedD = Set<Int>()
        
        for p in pairs {
            if usedT.contains(p.t) || usedD.contains(p.d) { continue }
            
            usedT.insert(p.t)
            usedD.insert(p.d)
            tracks[p.t].box = detections[p.d].box
            tracks[p.t].trail.append(tracks[p.t].center)
            tracks[p.t].missedFrames = 0
            tracks[p.t].age += 1
            tracks[p.t].smoothedDistanceCm = DistanceEstimator.smoothed(previous: tracks[p.t].smoothedDistanceCm, new: DistanceEstimator.distanceCm(for: tracks[p.t].box, group: tracks[p.t].group))
            
            if tracks[p.t].trail.count > maxTrails { tracks[p.t].trail.removeFirst() }
        }
        
        for t in tracks.indices where !usedT.contains(t) {
            tracks[t].missedFrames += 1
        }
        
        for d in detections.indices where !usedD.contains(d) {
            tracks.append(TrackedObject(id: nextID, label: detections[d].label, group: detections[d].group, box: detections[d].box, trail: [CGPoint(x: detections[d].box.midX, y: detections[d].box.midY)], missedFrames: 0, age: 1, smoothedDistanceCm: DistanceEstimator.distanceCm(for: detections[d].box, group: detections[d].group)))
            nextID += 1
        }
        
        tracks.removeAll { $0.missedFrames > maxMissed }


        return tracks
    }
}
