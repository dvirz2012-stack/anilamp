import SwiftUI

struct ContentView: View {
    @StateObject private var camera = CameraManager()
    
    private var zoneGrid: [[Int]] {
        ZoneGrid.counts(for: camera.tracks)
    }
    
    var body: some View {
        HStack(alignment: .top) {
            CameraPreviewView(session: camera.captureSession)
                .aspectRatio(16.0/9.0, contentMode: .fit)
                .overlay { Canvas { context, size in
                    for t in camera.tracks {
                        let dist = t.smoothedDistanceCm
                        let pts = t.trail.suffix(30).map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }
                        let trail = Path { path in
                            guard let first = pts.first else { return }
                            path.move(to: first)
                            for point in pts.dropFirst() { path.addLine(to: point) }

                        }

                        let rect = CGRect(
                            x: t.box.origin.x * size.width,
                            y: t.box.origin.y * size.height,
                            width: t.box.width * size.width,
                            height: t.box.height * size.height
                        )
                        let color: Color
                        switch t.group {
                            case .person: color = .green
                            case .animal: color = .red
                            case .vehicle: color = .orange
                        }
                        context.stroke(Path(rect), with: .color(color), lineWidth: 3)
                        let distText = dist.map { String(format: " · %.1f m", $0 / 100) } ?? ""
                        context.draw(Text("\(t.label) #\(t.id)\(distText)").foregroundStyle(color), at: CGPoint(x: rect.minX, y: rect.minY - 10), anchor: .leading)
                        context.stroke(trail, with: .color(color), lineWidth: 2)
                    }
                }}
                ZoneGridView(grid: zoneGrid).padding()
        }.task { await camera.setUpCaptureSession(); camera.startSession() }.onDisappear {
            camera.stopSession()
        }
    }
}
