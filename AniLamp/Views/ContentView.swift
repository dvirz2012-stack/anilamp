import SwiftUI

struct ContentView: View {
    @StateObject private var camera = CameraManager()
    var body: some View {
        ZStack {
            CameraPreviewView(session: camera.captureSession)
        }.task { await camera.setUpCaptureSession(); camera.startSession() }.onDisappear {
            camera.stopSession()
        }
    }
}

