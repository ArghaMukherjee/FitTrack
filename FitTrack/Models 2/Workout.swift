// Workout.swift
// Workout and Exercise Models

import Foundation
import SwiftUI

// MARK: - Workout Plan Model
struct WorkoutPlan: Identifiable, Codable {
    var id = UUID()
    var name: String
    var description: String
    var exercises: [Exercise]
    var scheduledDays: [WeekDay]
    var difficulty: Difficulty
    var estimatedDuration: Int // minutes
    var createdAt: Date
    var category: WorkoutCategory
    
    init(name: String, description: String = "", exercises: [Exercise] = [], scheduledDays: [WeekDay] = [], difficulty: Difficulty = .intermediate, category: WorkoutCategory = .fullBody) {
        self.name = name
        self.description = description
        self.exercises = exercises
        self.scheduledDays = scheduledDays
        self.difficulty = difficulty
        self.estimatedDuration = exercises.reduce(0) { $0 + $1.estimatedTime }
        self.createdAt = Date()
        self.category = category
    }
}

// MARK: - Exercise Model
struct Exercise: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var description: String
    var muscleGroups: [MuscleGroup]
    var sets: Int
    var reps: Int
    var restSeconds: Int
    var weight: Double? // optional weight in kg
    var duration: Int? // for timed exercises in seconds
    var imageSystemName: String
    var isSupportsCamera: Bool // if exercise can be tracked with camera
    
    var estimatedTime: Int {
        let setTime = (reps * 3) + restSeconds // roughly 3 seconds per rep
        return (sets * setTime) / 60 + 1 // convert to minutes, round up
    }
    
    static func == (lhs: Exercise, rhs: Exercise) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - Workout Session (History)
struct WorkoutSession: Identifiable, Codable {
    var id = UUID()
    var workoutPlanId: UUID
    var workoutName: String
    var startTime: Date
    var endTime: Date?
    var exercisesCompleted: [CompletedExercise]
    var caloriesBurned: Int
    var notes: String?
    
    var duration: TimeInterval? {
        guard let endTime = endTime else { return nil }
        return endTime.timeIntervalSince(startTime)
    }
}

struct CompletedExercise: Identifiable, Codable {
    var id = UUID()
    var exerciseId: UUID
    var exerciseName: String
    var setsCompleted: Int
    var repsPerSet: [Int]
    var weightUsed: Double?
    var formScore: Int? // 0-100 from camera analysis
}

// MARK: - Enums
enum WeekDay: String, Codable, CaseIterable, Identifiable {
    case monday, tuesday, wednesday, thursday, friday, saturday, sunday
    
    var id: String { rawValue }
    
    var shortName: String {
        String(rawValue.prefix(3)).capitalized
    }
    
    var fullName: String {
        rawValue.capitalized
    }
}

enum Difficulty: String, Codable, CaseIterable, Identifiable {
    case beginner, intermediate, advanced, expert
    
    var id: String { rawValue }
    
    var color: Color {
        switch self {
        case .beginner: return .green
        case .intermediate: return .blue
        case .advanced: return .orange
        case .expert: return .red
        }
    }
    
    var displayName: String {
        rawValue.capitalized
    }
}

enum MuscleGroup: String, Codable, CaseIterable, Identifiable {
    case chest, back, shoulders, biceps, triceps, forearms
    case abs, obliques, lowerBack
    case quads, hamstrings, glutes, calves
    case fullBody, cardio
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .lowerBack: return "Lower Back"
        case .fullBody: return "Full Body"
        default: return rawValue.capitalized
        }
    }
    
    var icon: String {
        switch self {
        case .chest: return "figure.arms.open"
        case .back: return "figure.walk"
        case .shoulders: return "figure.boxing"
        case .biceps, .triceps, .forearms: return "figure.strengthtraining.traditional"
        case .abs, .obliques, .lowerBack: return "figure.core.training"
        case .quads, .hamstrings, .glutes, .calves: return "figure.run"
        case .fullBody: return "figure.highintensity.intervaltraining"
        case .cardio: return "heart.fill"
        }
    }
}

enum WorkoutCategory: String, Codable, CaseIterable, Identifiable {
    case strength, cardio, hiit, flexibility, fullBody, upperBody, lowerBody, core
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .hiit: return "HIIT"
        case .fullBody: return "Full Body"
        case .upperBody: return "Upper Body"
        case .lowerBody: return "Lower Body"
        default: return rawValue.capitalized
        }
    }
    
    var color: Color {
        switch self {
        case .strength: return .blue
        case .cardio: return .red
        case .hiit: return .orange
        case .flexibility: return .purple
        case .fullBody: return .green
        case .upperBody: return .cyan
        case .lowerBody: return .indigo
        case .core: return .yellow
        }
    }
    
    var icon: String {
        switch self {
        case .strength: return "dumbbell.fill"
        case .cardio: return "heart.fill"
        case .hiit: return "flame.fill"
        case .flexibility: return "figure.yoga"
        case .fullBody: return "figure.highintensity.intervaltraining"
        case .upperBody: return "figure.arms.open"
        case .lowerBody: return "figure.run"
        case .core: return "figure.core.training"
        }
    }
}

// MARK: - Sample Data
extension WorkoutPlan {
    static let sampleWorkouts: [WorkoutPlan] = [
        WorkoutPlan(
            name: "Full Body Power",
            description: "Complete full body workout targeting all major muscle groups",
            exercises: Exercise.sampleExercises,
            scheduledDays: [.monday, .wednesday, .friday],
            difficulty: .intermediate,
            category: .fullBody
        ),
        WorkoutPlan(
            name: "HIIT Cardio Blast",
            description: "High intensity interval training for maximum calorie burn",
            exercises: [Exercise.sampleExercises[3], Exercise.sampleExercises[4]],
            scheduledDays: [.tuesday, .thursday],
            difficulty: .advanced,
            category: .hiit
        ),
        WorkoutPlan(
            name: "Upper Body Strength",
            description: "Focus on chest, back, shoulders and arms",
            exercises: [Exercise.sampleExercises[1]],
            scheduledDays: [.monday, .thursday],
            difficulty: .intermediate,
            category: .upperBody
        )
    ]
}

extension Exercise {
    static let sampleExercises: [Exercise] = [
        Exercise(
            name: "Squats",
            description: "Stand with feet shoulder-width apart, lower your body by bending knees",
            muscleGroups: [.quads, .glutes, .hamstrings],
            sets: 4,
            reps: 12,
            restSeconds: 60,
            weight: nil,
            duration: nil,
            imageSystemName: "figure.strengthtraining.functional",
            isSupportsCamera: true
        ),
        Exercise(
            name: "Push-ups",
            description: "Classic push-up position, lower chest to ground and push back up",
            muscleGroups: [.chest, .triceps, .shoulders],
            sets: 3,
            reps: 15,
            restSeconds: 45,
            weight: nil,
            duration: nil,
            imageSystemName: "figure.strengthtraining.traditional",
            isSupportsCamera: true
        ),
        Exercise(
            name: "Lunges",
            description: "Step forward and lower your body until both knees are at 90 degrees",
            muscleGroups: [.quads, .glutes, .hamstrings],
            sets: 3,
            reps: 10,
            restSeconds: 45,
            weight: nil,
            duration: nil,
            imageSystemName: "figure.walk",
            isSupportsCamera: true
        ),
        Exercise(
            name: "Jumping Jacks",
            description: "Jump while spreading legs and raising arms overhead",
            muscleGroups: [.cardio, .fullBody],
            sets: 3,
            reps: 30,
            restSeconds: 30,
            weight: nil,
            duration: nil,
            imageSystemName: "figure.jumprope",
            isSupportsCamera: true
        ),
        Exercise(
            name: "Plank",
            description: "Hold a push-up position with your body in a straight line",
            muscleGroups: [.abs, .obliques, .lowerBack],
            sets: 3,
            reps: 1,
            restSeconds: 60,
            weight: nil,
            duration: 45,
            imageSystemName: "figure.core.training",
            isSupportsCamera: true
        ),
        Exercise(
            name: "Deadlifts",
            description: "Lift barbell from ground to hip level with straight back",
            muscleGroups: [.back, .glutes, .hamstrings],
            sets: 4,
            reps: 8,
            restSeconds: 90,
            weight: 60,
            duration: nil,
            imageSystemName: "figure.strengthtraining.traditional",
            isSupportsCamera: false
        ),
        Exercise(
            name: "Bicep Curls",
            description: "Curl dumbbells from thighs to shoulders",
            muscleGroups: [.biceps],
            sets: 3,
            reps: 12,
            restSeconds: 45,
            weight: 10,
            duration: nil,
            imageSystemName: "dumbbell.fill",
            isSupportsCamera: false
        )
    ]
}
