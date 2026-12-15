import SwiftUI

struct ContentView: View {
    @StateObject private var camera = CameraManager()
    var body: some View {
        ZStack {
            CameraPreviewView(session: camera.captureSession)
                .aspectRatio(16.0/9.0, contentMode: .fit)
                .overlay { Canvas { context, size in
                    for d in camera.detections {
                        let rect = CGRect(
                            x: d.box.origin.x * size.width,
                            y: d.box.origin.y * size.height,
                            width: d.box.width * size.width,
                            height: d.box.height * size.height
                        )
                        let color: Color
                        switch d.group {
                            case .person: color = .green
                            case .animal: color = .red
                            case .vehicle: color = .orange
                        }
                        context.stroke(Path(rect), with: .color(color), lineWidth: 3)
                        context.draw(Text(d.label).foregroundStyle(color), at: CGPoint(x: rect.minX, y: rect.minY - 10), anchor: .leading)
                    }
                    
                }}
        }.task { await camera.setUpCaptureSession(); camera.startSession() }.onDisappear {
            camera.stopSession()
        }
    }
}

