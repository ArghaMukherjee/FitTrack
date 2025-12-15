// DietPlan.swift
// Diet and Nutrition Models

import Foundation
import SwiftUI

// MARK: - Diet Plan Model
struct DietPlan: Identifiable, Codable {
    var id = UUID()
    var name: String
    var description: String
    var dailyCalorieTarget: Int
    var proteinTarget: Int // grams
    var carbsTarget: Int // grams
    var fatTarget: Int // grams
    var meals: [Meal]
    var createdAt: Date
    var goalType: DietGoal
    
    init(name: String, description: String = "", dailyCalorieTarget: Int = 2000, proteinTarget: Int = 150, carbsTarget: Int = 200, fatTarget: Int = 65, meals: [Meal] = [], goalType: DietGoal = .maintain) {
        self.name = name
        self.description = description
        self.dailyCalorieTarget = dailyCalorieTarget
        self.proteinTarget = proteinTarget
        self.carbsTarget = carbsTarget
        self.fatTarget = fatTarget
        self.meals = meals
        self.createdAt = Date()
        self.goalType = goalType
    }
    
    var totalCalories: Int {
        meals.reduce(0) { $0 + $1.totalCalories }
    }
    
    var totalProtein: Int {
        meals.reduce(0) { $0 + $1.totalProtein }
    }
    
    var totalCarbs: Int {
        meals.reduce(0) { $0 + $1.totalCarbs }
    }
    
    var totalFat: Int {
        meals.reduce(0) { $0 + $1.totalFat }
    }
    
    var calorieProgress: Double {
        min(Double(totalCalories) / Double(dailyCalorieTarget), 1.0)
    }
}

// MARK: - Meal Model
struct Meal: Identifiable, Codable {
    var id = UUID()
    var name: String
    var mealType: MealType
    var scheduledTime: Date?
    var foods: [FoodItem]
    var notes: String?
    
    var totalCalories: Int {
        foods.reduce(0) { $0 + $1.calories }
    }
    
    var totalProtein: Int {
        foods.reduce(0) { $0 + $1.protein }
    }
    
    var totalCarbs: Int {
        foods.reduce(0) { $0 + $1.carbs }
    }
    
    var totalFat: Int {
        foods.reduce(0) { $0 + $1.fat }
    }
}

// MARK: - Food Item Model
struct FoodItem: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var brand: String?
    var servingSize: String
    var servingAmount: Double
    var calories: Int
    var protein: Int
    var carbs: Int
    var fat: Int
    var fiber: Int?
    var sugar: Int?
    var sodium: Int? // mg
    var category: FoodCategory
    
    static func == (lhs: FoodItem, rhs: FoodItem) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - Daily Log
struct DailyNutritionLog: Identifiable, Codable {
    var id = UUID()
    var date: Date
    var meals: [Meal]
    var waterIntake: Double // liters
    var notes: String?
    
    var totalCalories: Int {
        meals.reduce(0) { $0 + $1.totalCalories }
    }
}

// MARK: - Enums
enum MealType: String, Codable, CaseIterable, Identifiable {
    case breakfast, lunch, dinner, snack, preworkout, postworkout
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .preworkout: return "Pre-Workout"
        case .postworkout: return "Post-Workout"
        default: return rawValue.capitalized
        }
    }
    
    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.fill"
        case .snack: return "carrot.fill"
        case .preworkout: return "bolt.fill"
        case .postworkout: return "checkmark.circle.fill"
        }
    }
    
    var defaultTime: (hour: Int, minute: Int) {
        switch self {
        case .breakfast: return (8, 0)
        case .lunch: return (12, 30)
        case .dinner: return (19, 0)
        case .snack: return (15, 0)
        case .preworkout: return (6, 0)
        case .postworkout: return (7, 30)
        }
    }
}

enum FoodCategory: String, Codable, CaseIterable, Identifiable {
    case protein, carbs, vegetables, fruits, dairy, fats, beverages, supplements
    
    var id: String { rawValue }
    
    var displayName: String {
        rawValue.capitalized
    }
    
    var icon: String {
        switch self {
        case .protein: return "fish.fill"
        case .carbs: return "takeoutbag.and.cup.and.straw.fill"
        case .vegetables: return "leaf.fill"
        case .fruits: return "apple.logo"
        case .dairy: return "cup.and.saucer.fill"
        case .fats: return "drop.fill"
        case .beverages: return "waterbottle.fill"
        case .supplements: return "pills.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .protein: return .red
        case .carbs: return .orange
        case .vegetables: return .green
        case .fruits: return .pink
        case .dairy: return .white
        case .fats: return .yellow
        case .beverages: return .blue
        case .supplements: return .purple
        }
    }
}

enum DietGoal: String, Codable, CaseIterable, Identifiable {
    case lose, maintain, gain, bulk
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .lose: return "Lose Weight"
        case .maintain: return "Maintain"
        case .gain: return "Gain Weight"
        case .bulk: return "Bulk Up"
        }
    }
    
    var icon: String {
        switch self {
        case .lose: return "arrow.down.circle.fill"
        case .maintain: return "equal.circle.fill"
        case .gain: return "arrow.up.circle.fill"
        case .bulk: return "arrow.up.forward.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .lose: return .green
        case .maintain: return .blue
        case .gain: return .orange
        case .bulk: return .red
        }
    }
}

// MARK: - Sample Data
extension DietPlan {
    static let samplePlan = DietPlan(
        name: "Muscle Building Plan",
        description: "High protein diet for muscle growth",
        dailyCalorieTarget: 2500,
        proteinTarget: 180,
        carbsTarget: 280,
        fatTarget: 70,
        meals: Meal.sampleMeals,
        goalType: .gain
    )
}

extension Meal {
    static let sampleMeals: [Meal] = [
        Meal(
            name: "Power Breakfast",
            mealType: .breakfast,
            scheduledTime: nil,
            foods: [FoodItem.sampleFoods[0], FoodItem.sampleFoods[1]],
            notes: nil
        ),
        Meal(
            name: "Protein Lunch",
            mealType: .lunch,
            scheduledTime: nil,
            foods: [FoodItem.sampleFoods[2], FoodItem.sampleFoods[3]],
            notes: nil
        ),
        Meal(
            name: "Balanced Dinner",
            mealType: .dinner,
            scheduledTime: nil,
            foods: [FoodItem.sampleFoods[4], FoodItem.sampleFoods[5]],
            notes: nil
        )
    ]
}

extension FoodItem {
    static let sampleFoods: [FoodItem] = [
        FoodItem(
            name: "Scrambled Eggs",
            brand: nil,
            servingSize: "3 eggs",
            servingAmount: 3,
            calories: 220,
            protein: 18,
            carbs: 2,
            fat: 15,
            fiber: 0,
            sugar: 1,
            sodium: 350,
            category: .protein
        ),
        FoodItem(
            name: "Whole Wheat Toast",
            brand: nil,
            servingSize: "2 slices",
            servingAmount: 2,
            calories: 160,
            protein: 6,
            carbs: 30,
            fat: 2,
            fiber: 4,
            sugar: 4,
            sodium: 280,
            category: .carbs
        ),
        FoodItem(
            name: "Grilled Chicken Breast",
            brand: nil,
            servingSize: "200g",
            servingAmount: 200,
            calories: 330,
            protein: 62,
            carbs: 0,
            fat: 7,
            fiber: 0,
            sugar: 0,
            sodium: 150,
            category: .protein
        ),
        FoodItem(
            name: "Brown Rice",
            brand: nil,
            servingSize: "1 cup cooked",
            servingAmount: 1,
            calories: 215,
            protein: 5,
            carbs: 45,
            fat: 2,
            fiber: 4,
            sugar: 0,
            sodium: 10,
            category: .carbs
        ),
        FoodItem(
            name: "Salmon Fillet",
            brand: nil,
            servingSize: "150g",
            servingAmount: 150,
            calories: 280,
            protein: 40,
            carbs: 0,
            fat: 12,
            fiber: 0,
            sugar: 0,
            sodium: 80,
            category: .protein
        ),
        FoodItem(
            name: "Mixed Vegetables",
            brand: nil,
            servingSize: "1 cup",
            servingAmount: 1,
            calories: 80,
            protein: 4,
            carbs: 15,
            fat: 1,
            fiber: 5,
            sugar: 6,
            sodium: 40,
            category: .vegetables
        ),
        FoodItem(
            name: "Greek Yogurt",
            brand: "Chobani",
            servingSize: "170g",
            servingAmount: 170,
            calories: 100,
            protein: 17,
            carbs: 6,
            fat: 0,
            fiber: 0,
            sugar: 4,
            sodium: 55,
            category: .dairy
        ),
        FoodItem(
            name: "Whey Protein Shake",
            brand: "Optimum Nutrition",
            servingSize: "1 scoop",
            servingAmount: 1,
            calories: 120,
            protein: 24,
            carbs: 3,
            fat: 1,
            fiber: 0,
            sugar: 1,
            sodium: 130,
            category: .supplements
        )
    ]
}
