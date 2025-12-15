// UserProfile.swift
// User Profile and Settings Model

import Foundation
import SwiftUI

// MARK: - User Profile
struct UserProfile: Identifiable, Codable {
    var id = UUID()
    var name: String
    var email: String?
    var dateOfBirth: Date?
    var gender: Gender?
    var height: Double? // cm
    var weight: Double? // kg
    var targetWeight: Double? // kg
    var activityLevel: ActivityLevel
    var fitnessGoal: FitnessGoal
    var createdAt: Date
    var avatarSystemName: String
    
    init(
        name: String = "Athlete",
        email: String? = nil,
        dateOfBirth: Date? = nil,
        gender: Gender? = nil,
        height: Double? = nil,
        weight: Double? = nil,
        targetWeight: Double? = nil,
        activityLevel: ActivityLevel = .moderate,
        fitnessGoal: FitnessGoal = .buildMuscle,
        avatarSystemName: String = "person.circle.fill"
    ) {
        self.name = name
        self.email = email
        self.dateOfBirth = dateOfBirth
        self.gender = gender
        self.height = height
        self.weight = weight
        self.targetWeight = targetWeight
        self.activityLevel = activityLevel
        self.fitnessGoal = fitnessGoal
        self.createdAt = Date()
        self.avatarSystemName = avatarSystemName
    }
    
    var age: Int? {
        guard let dob = dateOfBirth else { return nil }
        let calendar = Calendar.current
        let now = Date()
        let ageComponents = calendar.dateComponents([.year], from: dob, to: now)
        return ageComponents.year
    }
    
    var bmi: Double? {
        guard let height = height, let weight = weight, height > 0 else { return nil }
        let heightInMeters = height / 100
        return weight / (heightInMeters * heightInMeters)
    }
    
    var bmiCategory: String? {
        guard let bmi = bmi else { return nil }
        switch bmi {
        case ..<18.5: return "Underweight"
        case 18.5..<25: return "Normal"
        case 25..<30: return "Overweight"
        default: return "Obese"
        }
    }
    
    // Basal Metabolic Rate using Mifflin-St Jeor equation
    var bmr: Int? {
        guard let weight = weight, let height = height, let age = age, let gender = gender else { return nil }
        let base = (10 * weight) + (6.25 * height) - (5 * Double(age))
        switch gender {
        case .male: return Int(base + 5)
        case .female: return Int(base - 161)
        case .other: return Int(base - 78)
        }
    }
    
    // Total Daily Energy Expenditure
    var tdee: Int? {
        guard let bmr = bmr else { return nil }
        return Int(Double(bmr) * activityLevel.multiplier)
    }
    
    // Recommended daily calories based on goal
    var recommendedCalories: Int? {
        guard let tdee = tdee else { return nil }
        return tdee + fitnessGoal.calorieAdjustment
    }
}

// MARK: - Statistics
struct UserStats: Identifiable, Codable {
    var id = UUID()
    var userId: UUID
    var totalWorkouts: Int
    var totalMinutesExercised: Int
    var totalCaloriesBurned: Int
    var currentStreak: Int
    var longestStreak: Int
    var totalWeightLifted: Double // kg
    var lastWorkoutDate: Date?
    
    init(userId: UUID) {
        self.userId = userId
        self.totalWorkouts = 0
        self.totalMinutesExercised = 0
        self.totalCaloriesBurned = 0
        self.currentStreak = 0
        self.longestStreak = 0
        self.totalWeightLifted = 0
        self.lastWorkoutDate = nil
    }
}

// MARK: - Weight Entry for tracking
struct WeightEntry: Identifiable, Codable {
    var id = UUID()
    var date: Date
    var weight: Double
    var notes: String?
}

// MARK: - Enums
enum Gender: String, Codable, CaseIterable, Identifiable {
    case male, female, other
    
    var id: String { rawValue }
    
    var displayName: String {
        rawValue.capitalized
    }
}

enum ActivityLevel: String, Codable, CaseIterable, Identifiable {
    case sedentary, light, moderate, active, veryActive
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .sedentary: return "Sedentary"
        case .light: return "Lightly Active"
        case .moderate: return "Moderately Active"
        case .active: return "Active"
        case .veryActive: return "Very Active"
        }
    }
    
    var description: String {
        switch self {
        case .sedentary: return "Little to no exercise"
        case .light: return "Light exercise 1-3 days/week"
        case .moderate: return "Moderate exercise 3-5 days/week"
        case .active: return "Hard exercise 6-7 days/week"
        case .veryActive: return "Very hard exercise & physical job"
        }
    }
    
    var multiplier: Double {
        switch self {
        case .sedentary: return 1.2
        case .light: return 1.375
        case .moderate: return 1.55
        case .active: return 1.725
        case .veryActive: return 1.9
        }
    }
}

enum FitnessGoal: String, Codable, CaseIterable, Identifiable {
    case loseWeight, maintain, buildMuscle, improveEndurance, gainStrength
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .loseWeight: return "Lose Weight"
        case .maintain: return "Maintain Weight"
        case .buildMuscle: return "Build Muscle"
        case .improveEndurance: return "Improve Endurance"
        case .gainStrength: return "Gain Strength"
        }
    }
    
    var icon: String {
        switch self {
        case .loseWeight: return "arrow.down.circle.fill"
        case .maintain: return "equal.circle.fill"
        case .buildMuscle: return "figure.strengthtraining.traditional"
        case .improveEndurance: return "figure.run"
        case .gainStrength: return "bolt.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .loseWeight: return .green
        case .maintain: return .blue
        case .buildMuscle: return .orange
        case .improveEndurance: return .purple
        case .gainStrength: return .red
        }
    }
    
    var calorieAdjustment: Int {
        switch self {
        case .loseWeight: return -500
        case .maintain: return 0
        case .buildMuscle: return 300
        case .improveEndurance: return 200
        case .gainStrength: return 400
        }
    }
}

// MARK: - Sample Data
extension UserProfile {
    static let sample = UserProfile(
        name: "Alex Johnson",
        email: "alex@example.com",
        dateOfBirth: Calendar.current.date(byAdding: .year, value: -28, to: Date()),
        gender: .male,
        height: 178,
        weight: 75,
        targetWeight: 80,
        activityLevel: .active,
        fitnessGoal: .buildMuscle,
        avatarSystemName: "person.circle.fill"
    )
}

extension UserStats {
    static let sample = UserStats(userId: UserProfile.sample.id)
}
