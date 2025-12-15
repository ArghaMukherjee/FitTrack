// ActiveWorkoutView.swift
// Real-time workout session with timer and progress

import SwiftUI

struct ActiveWorkoutView: View {
    @Environment(\.dismiss) private var dismiss
    
    let workout: WorkoutPlan
    
    @State private var currentExerciseIndex = 0
    @State private var currentSet = 1
    @State private var isResting = false
    @State private var restTimeRemaining = 0
    @State private var workoutStartTime = Date()
    @State private var elapsedTime: TimeInterval = 0
    @State private var completedExercises: Set<UUID> = []
    @State private var showingComplete = false
    @State private var showingCamera = false
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var currentExercise: Exercise {
        workout.exercises[currentExerciseIndex]
    }
    
    var progress: Double {
        Double(completedExercises.count) / Double(workout.exercises.count)
    }
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color.black, Color(red: 0.05, green: 0.1, blue: 0.15)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Progress Bar
                progressBar
                
                // Main Content
                ScrollView {
                    VStack(spacing: 24) {
                        if isResting {
                            restView
                        } else {
                            exerciseView
                        }
                        
                        // Exercise List
                        exerciseList
                    }
                    .padding()
                }
                
                // Bottom Actions
                bottomActions
            }
        }
        .onReceive(timer) { _ in
            updateTimer()
        }
        .fullScreenCover(isPresented: $showingComplete) {
            WorkoutCompleteView(workout: workout, duration: elapsedTime)
        }
        .fullScreenCover(isPresented: $showingCamera) {
            CameraWorkoutView(exercise: currentExercise)
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack {
                Text(workout.name)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(formatTime(elapsedTime))
                    .font(.subheadline.monospacedDigit())
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button {
                showingComplete = true
            } label: {
                Text("Finish")
                    .font(.subheadline.bold())
                    .foregroundColor(.blue)
            }
        }
        .padding()
    }
    
    // MARK: - Progress Bar
    private var progressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.3))
                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * progress)
                    .animation(.spring(), value: progress)
            }
        }
        .frame(height: 6)
        .padding(.horizontal)
    }
    
    // MARK: - Exercise View
    private var exerciseView: some View {
        VStack(spacing: 20) {
            // Exercise Icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.blue.opacity(0.3), .purple.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                
                Image(systemName: currentExercise.imageSystemName)
                    .font(.system(size: 50))
                    .foregroundColor(.white)
            }
            
            Text(currentExercise.name)
                .font(.title.bold())
                .foregroundColor(.white)
            
            // Camera button for supported exercises
            if currentExercise.isSupportsCamera {
                Button {
                    showingCamera = true
                } label: {
                    HStack {
                        Image(systemName: "camera.fill")
                        Text("Use AI Coach")
                    }
                    .font(.subheadline.bold())
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .clipShape(Capsule())
                }
            }
            
            // Sets and Reps
            HStack(spacing: 40) {
                VStack {
                    Text("Set")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(currentSet)/\(currentExercise.sets)")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                }
                
                VStack {
                    Text("Reps")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(currentExercise.reps)")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                }
                
                if let weight = currentExercise.weight {
                    VStack {
                        Text("Weight")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(Int(weight))kg")
                            .font(.title2.bold())
                            .foregroundColor(.orange)
                    }
                }
            }
            .padding()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
    }
    
    // MARK: - Rest View
    private var restView: some View {
        VStack(spacing: 20) {
            Text("Rest")
                .font(.headline)
                .foregroundColor(.secondary)
            
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.3), lineWidth: 12)
                    .frame(width: 150, height: 150)
                
                Circle()
                    .trim(from: 0, to: Double(restTimeRemaining) / Double(currentExercise.restSeconds))
                    .stroke(
                        LinearGradient(
                            colors: [.green, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .frame(width: 150, height: 150)
                    .rotationEffect(.degrees(-90))
                
                Text("\(restTimeRemaining)")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            Text("Next: \(currentSet < currentExercise.sets ? "Set \(currentSet + 1)" : "Next Exercise")")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Button("Skip Rest") {
                endRest()
            }
            .font(.subheadline.bold())
            .foregroundColor(.blue)
        }
    }
    
    // MARK: - Exercise List
    private var exerciseList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Exercises")
                .font(.headline)
                .foregroundColor(.secondary)
            
            ForEach(Array(workout.exercises.enumerated()), id: \.element.id) { index, exercise in
                HStack {
                    ZStack {
                        Circle()
                            .fill(completedExercises.contains(exercise.id) ? Color.green : 
                                  index == currentExerciseIndex ? Color.blue : Color.gray.opacity(0.3))
                            .frame(width: 30, height: 30)
                        
                        if completedExercises.contains(exercise.id) {
                            Image(systemName: "checkmark")
                                .font(.caption.bold())
                                .foregroundColor(.white)
                        } else {
                            Text("\(index + 1)")
                                .font(.caption.bold())
                                .foregroundColor(.white)
                        }
                    }
                    
                    Text(exercise.name)
                        .font(.subheadline)
                        .foregroundColor(index == currentExerciseIndex ? .white : .secondary)
                    
                    Spacer()
                    
                    Text("\(exercise.sets)×\(exercise.reps)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 8)
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
    
    // MARK: - Bottom Actions
    private var bottomActions: some View {
        HStack(spacing: 20) {
            Button {
                previousSet()
            } label: {
                Image(systemName: "arrow.backward.circle.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.secondary)
            }
            .disabled(currentExerciseIndex == 0 && currentSet == 1)
            
            Button {
                completeSet()
            } label: {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                    .overlay {
                        Image(systemName: isResting ? "forward.fill" : "checkmark")
                            .font(.title)
                            .foregroundColor(.white)
                    }
            }
            
            Button {
                skipExercise()
            } label: {
                Image(systemName: "arrow.forward.circle.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
    }
    
    // MARK: - Actions
    private func updateTimer() {
        elapsedTime = Date().timeIntervalSince(workoutStartTime)
        
        if isResting && restTimeRemaining > 0 {
            restTimeRemaining -= 1
            if restTimeRemaining == 0 {
                endRest()
            }
        }
    }
    
    private func completeSet() {
        if isResting {
            endRest()
            return
        }
        
        if currentSet < currentExercise.sets {
            // Start rest, then next set
            currentSet += 1
            startRest()
        } else {
            // Complete exercise
            completedExercises.insert(currentExercise.id)
            if currentExerciseIndex < workout.exercises.count - 1 {
                currentExerciseIndex += 1
                currentSet = 1
                startRest()
            } else {
                showingComplete = true
            }
        }
    }
    
    private func startRest() {
        isResting = true
        restTimeRemaining = currentExercise.restSeconds
    }
    
    private func endRest() {
        isResting = false
        restTimeRemaining = 0
    }
    
    private func previousSet() {
        if currentSet > 1 {
            currentSet -= 1
        } else if currentExerciseIndex > 0 {
            currentExerciseIndex -= 1
            currentSet = currentExercise.sets
        }
        isResting = false
    }
    
    private func skipExercise() {
        if currentExerciseIndex < workout.exercises.count - 1 {
            currentExerciseIndex += 1
            currentSet = 1
            isResting = false
        }
    }
    
    private func formatTime(_ interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - Workout Complete View
struct WorkoutCompleteView: View {
    @Environment(\.dismiss) private var dismiss
    let workout: WorkoutPlan
    let duration: TimeInterval
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Celebration
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.green.opacity(0.3), .blue.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 150, height: 150)
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.green)
            }
            
            Text("Workout Complete! 🎉")
                .font(.title.bold())
                .foregroundColor(.white)
            
            Text(workout.name)
                .font(.headline)
                .foregroundColor(.secondary)
            
            // Stats
            HStack(spacing: 40) {
                VStack {
                    Text(formatTime(duration))
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    Text("Duration")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack {
                    Text("\(workout.exercises.count)")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    Text("Exercises")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack {
                    Text("~\(Int(duration / 60) * 8)")
                        .font(.title2.bold())
                        .foregroundColor(.orange)
                    Text("Calories")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
            
            Spacer()
            
            Button {
                dismiss()
            } label: {
                Text("Done")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding()
        }
        .background(
            LinearGradient(
                colors: [Color.black, Color(red: 0.05, green: 0.1, blue: 0.15)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }
    
    private func formatTime(_ interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    ActiveWorkoutView(workout: WorkoutPlan.sampleWorkouts.first!)
}
