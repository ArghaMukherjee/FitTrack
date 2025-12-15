// PoseDetectionService.swift
// Camera-based pose detection using Apple Vision Framework

import Foundation
import Vision
import AVFoundation
import Combine

// MARK: - Pose Detection Service
class PoseDetectionService: NSObject, ObservableObject {
    @Published var bodyPose: VNHumanBodyPoseObservation?
    @Published var detectedPoints: [VNHumanBodyPoseObservation.JointName: CGPoint] = [:]
    @Published var isDetecting = false
    @Published var errorMessage: String?
    
    private var videoOutput: AVCaptureVideoDataOutput?
    private let processingQueue = DispatchQueue(label: "pose.processing", qos: .userInteractive)
    
    // Pose request
    private lazy var poseRequest: VNDetectHumanBodyPoseRequest = {
        let request = VNDetectHumanBodyPoseRequest { [weak self] request, error in
            self?.handlePoseDetection(request: request, error: error)
        }
        return request
    }()
    
    // MARK: - Setup
    func setupVideoOutput(for session: AVCaptureSession) {
        let output = AVCaptureVideoDataOutput()
        output.setSampleBufferDelegate(self, queue: processingQueue)
        output.alwaysDiscardsLateVideoFrames = true
        
        if session.canAddOutput(output) {
            session.addOutput(output)
            videoOutput = output
        }
    }
    
    // MARK: - Handle Detection
    private func handlePoseDetection(request: VNRequest, error: Error?) {
        if let error = error {
            DispatchQueue.main.async {
                self.errorMessage = error.localizedDescription
            }
            return
        }
        
        guard let observations = request.results as? [VNHumanBodyPoseObservation],
              let pose = observations.first else {
            DispatchQueue.main.async {
                self.bodyPose = nil
                self.detectedPoints = [:]
            }
            return
        }
        
        DispatchQueue.main.async {
            self.bodyPose = pose
            self.extractJointPoints(from: pose)
        }
    }
    
    // MARK: - Extract Points
    private func extractJointPoints(from observation: VNHumanBodyPoseObservation) {
        var points: [VNHumanBodyPoseObservation.JointName: CGPoint] = [:]
        
        let jointNames: [VNHumanBodyPoseObservation.JointName] = [
            .nose, .neck,
            .leftShoulder, .rightShoulder,
            .leftElbow, .rightElbow,
            .leftWrist, .rightWrist,
            .leftHip, .rightHip,
            .leftKnee, .rightKnee,
            .leftAnkle, .rightAnkle
        ]
        
        for jointName in jointNames {
            if let point = try? observation.recognizedPoint(jointName),
               point.confidence > 0.3 {
                // Normalize coordinates (Vision uses bottom-left origin)
                points[jointName] = CGPoint(x: point.location.x, y: 1 - point.location.y)
            }
        }
        
        detectedPoints = points
    }
    
    // MARK: - Calculate Angle
    func calculateAngle(point1: CGPoint, vertex: CGPoint, point2: CGPoint) -> Double {
        let vector1 = CGPoint(x: point1.x - vertex.x, y: point1.y - vertex.y)
        let vector2 = CGPoint(x: point2.x - vertex.x, y: point2.y - vertex.y)
        
        let dot = vector1.x * vector2.x + vector1.y * vector2.y
        let mag1 = sqrt(vector1.x * vector1.x + vector1.y * vector1.y)
        let mag2 = sqrt(vector2.x * vector2.x + vector2.y * vector2.y)
        
        guard mag1 > 0 && mag2 > 0 else { return 0 }
        
        let cosAngle = dot / (mag1 * mag2)
        let clampedCos = max(-1, min(1, cosAngle))
        return acos(clampedCos) * 180 / .pi
    }
    
    // MARK: - Get Joint Angles
    func getKneeAngle(side: Side) -> Double? {
        let hip: VNHumanBodyPoseObservation.JointName = side == .left ? .leftHip : .rightHip
        let knee: VNHumanBodyPoseObservation.JointName = side == .left ? .leftKnee : .rightKnee
        let ankle: VNHumanBodyPoseObservation.JointName = side == .left ? .leftAnkle : .rightAnkle
        
        guard let hipPoint = detectedPoints[hip],
              let kneePoint = detectedPoints[knee],
              let anklePoint = detectedPoints[ankle] else {
            return nil
        }
        
        return calculateAngle(point1: hipPoint, vertex: kneePoint, point2: anklePoint)
    }
    
    func getElbowAngle(side: Side) -> Double? {
        let shoulder: VNHumanBodyPoseObservation.JointName = side == .left ? .leftShoulder : .rightShoulder
        let elbow: VNHumanBodyPoseObservation.JointName = side == .left ? .leftElbow : .rightElbow
        let wrist: VNHumanBodyPoseObservation.JointName = side == .left ? .leftWrist : .rightWrist
        
        guard let shoulderPoint = detectedPoints[shoulder],
              let elbowPoint = detectedPoints[elbow],
              let wristPoint = detectedPoints[wrist] else {
            return nil
        }
        
        return calculateAngle(point1: shoulderPoint, vertex: elbowPoint, point2: wristPoint)
    }
    
    func getHipAngle(side: Side) -> Double? {
        let shoulder: VNHumanBodyPoseObservation.JointName = side == .left ? .leftShoulder : .rightShoulder
        let hip: VNHumanBodyPoseObservation.JointName = side == .left ? .leftHip : .rightHip
        let knee: VNHumanBodyPoseObservation.JointName = side == .left ? .leftKnee : .rightKnee
        
        guard let shoulderPoint = detectedPoints[shoulder],
              let hipPoint = detectedPoints[hip],
              let kneePoint = detectedPoints[knee] else {
            return nil
        }
        
        return calculateAngle(point1: shoulderPoint, vertex: hipPoint, point2: kneePoint)
    }
    
    enum Side {
        case left, right
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate
extension PoseDetectionService: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up, options: [:])
        
        do {
            try handler.perform([poseRequest])
        } catch {
            print("Pose detection error: \(error)")
        }
    }
}

// MARK: - Exercise Analyzer
class ExerciseAnalyzer: ObservableObject {
    @Published var currentState: ExerciseState = .ready
    @Published var repCount = 0
    @Published var formFeedback: String = "Get ready!"
    @Published var formScore: Int = 100
    
    private var lastState: ExerciseState = .ready
    private let poseService: PoseDetectionService
    
    init(poseService: PoseDetectionService) {
        self.poseService = poseService
    }
    
    // MARK: - Analyze Squat
    func analyzeSquat() {
        guard let leftKneeAngle = poseService.getKneeAngle(side: .left),
              let rightKneeAngle = poseService.getKneeAngle(side: .right) else {
            formFeedback = "Position yourself in frame"
            return
        }
        
        let avgKneeAngle = (leftKneeAngle + rightKneeAngle) / 2
        
        // Determine squat state
        if avgKneeAngle > 160 {
            currentState = .up
            formFeedback = "Standing position ✓"
        } else if avgKneeAngle < 100 {
            currentState = .down
            formFeedback = "Good depth! ✓"
            
            // Check form
            if avgKneeAngle < 70 {
                formFeedback = "Great depth! 💪"
                formScore = 100
            }
        } else {
            currentState = .transition
            formFeedback = "Go deeper..."
        }
        
        // Count rep when transitioning from down to up
        if lastState == .down && currentState == .up {
            repCount += 1
        }
        
        lastState = currentState
    }
    
    // MARK: - Analyze Push-Up
    func analyzePushUp() {
        guard let leftElbowAngle = poseService.getElbowAngle(side: .left),
              let rightElbowAngle = poseService.getElbowAngle(side: .right) else {
            formFeedback = "Position yourself in frame"
            return
        }
        
        let avgElbowAngle = (leftElbowAngle + rightElbowAngle) / 2
        
        if avgElbowAngle > 150 {
            currentState = .up
            formFeedback = "Arms extended ✓"
        } else if avgElbowAngle < 100 {
            currentState = .down
            formFeedback = "Chest down! ✓"
            formScore = 100
        } else {
            currentState = .transition
            formFeedback = "Go lower..."
        }
        
        if lastState == .down && currentState == .up {
            repCount += 1
        }
        
        lastState = currentState
    }
    
    // MARK: - Analyze Lunge
    func analyzeLunge() {
        guard let leftKneeAngle = poseService.getKneeAngle(side: .left),
              let rightKneeAngle = poseService.getKneeAngle(side: .right) else {
            formFeedback = "Position yourself in frame"
            return
        }
        
        // Front leg should be around 90 degrees
        let minAngle = min(leftKneeAngle, rightKneeAngle)
        
        if minAngle > 150 {
            currentState = .up
            formFeedback = "Standing position ✓"
        } else if minAngle < 110 {
            currentState = .down
            
            if minAngle < 100 && minAngle > 80 {
                formFeedback = "Perfect 90° angle! ✓"
                formScore = 100
            } else if minAngle < 80 {
                formFeedback = "Knee too far forward!"
                formScore = 70
            } else {
                formFeedback = "Go deeper..."
                formScore = 85
            }
        } else {
            currentState = .transition
        }
        
        if lastState == .down && currentState == .up {
            repCount += 1
        }
        
        lastState = currentState
    }
    
    // MARK: - Analyze Plank
    func analyzePlank() -> TimeInterval {
        // For plank, we check body alignment instead of reps
        guard let leftShoulderPoint = poseService.detectedPoints[.leftShoulder],
              let leftHipPoint = poseService.detectedPoints[.leftHip],
              let leftAnklePoint = poseService.detectedPoints[.leftAnkle] else {
            formFeedback = "Position yourself in frame"
            return 0
        }
        
        // Check if hips are aligned (not sagging or raised)
        let bodyAngle = poseService.calculateAngle(
            point1: leftShoulderPoint,
            vertex: leftHipPoint,
            point2: leftAnklePoint
        )
        
        if bodyAngle > 165 && bodyAngle < 195 {
            formFeedback = "Perfect form! Hold it! 💪"
            formScore = 100
            currentState = .holding
        } else if bodyAngle < 160 {
            formFeedback = "Hips too low, lift up!"
            formScore = 70
        } else if bodyAngle > 200 {
            formFeedback = "Hips too high, lower them!"
            formScore = 70
        }
        
        return 0 // Plank doesn't count reps
    }
    
    // MARK: - Reset
    func reset() {
        repCount = 0
        currentState = .ready
        lastState = .ready
        formFeedback = "Get ready!"
        formScore = 100
    }
    
    // MARK: - Exercise State
    enum ExerciseState {
        case ready
        case up
        case down
        case transition
        case holding // for plank
    }
}
