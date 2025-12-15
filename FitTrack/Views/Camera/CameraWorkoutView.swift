// CameraWorkoutView.swift
// Real-time camera view with pose detection

import SwiftUI
import AVFoundation
import Vision

struct CameraWorkoutView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var cameraManager = CameraManager()
    @StateObject private var poseService = PoseDetectionService()
    
    var exercise: Exercise?
    @State private var selectedExercise: SupportedExercise = .squats
    @State private var isSessionActive = false
    @State private var repCount = 0
    @State private var formScore = 100
    @State private var feedback = "Get ready!"
    @State private var sessionDuration: TimeInterval = 0
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            CameraPreviewView(session: cameraManager.session)
                .ignoresSafeArea()
            
            PoseOverlayView(points: poseService.detectedPoints)
            
            VStack {
                topBar
                Spacer()
                if isSessionActive { exerciseInfoCard }
                bottomControls
            }
        }
        .onAppear { setupCamera() }
        .onDisappear { cameraManager.stopSession() }
        .onReceive(timer) { _ in
            if isSessionActive { sessionDuration += 1 }
        }
    }
    
    private func setupCamera() {
        cameraManager.checkPermissions()
        poseService.setupVideoOutput(for: cameraManager.session)
        cameraManager.startSession()
    }
    
    private var topBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title).foregroundColor(.white)
            }
            Spacer()
            if isSessionActive {
                Text(formatTime(sessionDuration))
                    .font(.title2.monospacedDigit().bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 20).padding(.vertical, 10)
                    .background(.ultraThinMaterial, in: Capsule())
            }
            Spacer()
            Color.clear.frame(width: 44)
        }
        .padding()
    }
    
    private var exerciseInfoCard: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading) {
                    Text("REPS").font(.caption.bold()).foregroundColor(.secondary)
                    Text("\(repCount)")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("FORM").font(.caption.bold()).foregroundColor(.secondary)
                    ZStack {
                        Circle().stroke(Color.gray.opacity(0.3), lineWidth: 6)
                        Circle().trim(from: 0, to: Double(formScore) / 100)
                            .stroke(Color.green, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        Text("\(formScore)%").font(.caption.bold()).foregroundColor(.white)
                    }.frame(width: 50, height: 50)
                }
            }
            Text(feedback)
                .font(.headline).foregroundColor(.white)
                .padding(.horizontal, 16).padding(.vertical, 8)
                .background(Color.green).clipShape(Capsule())
        }
        .padding(20)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
        .padding(.horizontal)
    }
    
    private var bottomControls: some View {
        VStack(spacing: 16) {
            Text(selectedExercise.displayName).font(.headline).foregroundColor(.white)
            HStack(spacing: 40) {
                Button { repCount = 0; sessionDuration = 0 } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.title2).foregroundColor(.white)
                        .frame(width: 50, height: 50)
                        .background(.ultraThinMaterial, in: Circle())
                }
                Button { isSessionActive.toggle() } label: {
                    Image(systemName: isSessionActive ? "stop.fill" : "play.fill")
                        .font(.title).foregroundColor(.white)
                        .frame(width: 80, height: 80)
                        .background(LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .clipShape(Circle())
                }
                Button { cameraManager.switchCamera() } label: {
                    Image(systemName: "camera.rotate.fill")
                        .font(.title2).foregroundColor(.white)
                        .frame(width: 50, height: 50)
                        .background(.ultraThinMaterial, in: Circle())
                }
            }
        }
        .padding(.vertical, 30)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
    }
    
    private func formatTime(_ interval: TimeInterval) -> String {
        String(format: "%02d:%02d", Int(interval) / 60, Int(interval) % 60)
    }
}

enum SupportedExercise: String, CaseIterable {
    case squats, pushups, lunges, plank
    var displayName: String {
        switch self {
        case .squats: return "Squats"
        case .pushups: return "Push-ups"
        case .lunges: return "Lunges"
        case .plank: return "Plank"
        }
    }
}

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        layer.frame = UIScreen.main.bounds
        view.layer.addSublayer(layer)
        return view
    }
    func updateUIView(_ uiView: UIView, context: Context) {}
}

struct PoseOverlayView: View {
    let points: [VNHumanBodyPoseObservation.JointName: CGPoint]
    var body: some View {
        GeometryReader { geo in
            ForEach(Array(points.keys), id: \.rawValue) { joint in
                if let point = points[joint] {
                    Circle().fill(.blue).frame(width: 12, height: 12)
                        .position(x: point.x * geo.size.width, y: point.y * geo.size.height)
                }
            }
        }
    }
}

class CameraManager: NSObject, ObservableObject {
    @Published var isFrontCamera = true
    let session = AVCaptureSession()
    private var currentInput: AVCaptureDeviceInput?
    
    func checkPermissions() {
        if AVCaptureDevice.authorizationStatus(for: .video) == .authorized {
            setupCamera()
        } else {
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted { DispatchQueue.main.async { self?.setupCamera() } }
            }
        }
    }
    
    func setupCamera() {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: isFrontCamera ? .front : .back) else { return }
        do {
            let input = try AVCaptureDeviceInput(device: device)
            session.beginConfiguration()
            if let current = currentInput { session.removeInput(current) }
            if session.canAddInput(input) { session.addInput(input); currentInput = input }
            session.commitConfiguration()
        } catch { print("Camera error: \(error)") }
    }
    
    func startSession() { DispatchQueue.global(qos: .userInitiated).async { self.session.startRunning() } }
    func stopSession() { session.stopRunning() }
    func switchCamera() { isFrontCamera.toggle(); setupCamera() }
}

#Preview { CameraWorkoutView() }
