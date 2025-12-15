// DashboardView.swift
// Main home screen with workout summary and quick actions

import SwiftUI

struct DashboardView: View {
    @State private var userProfile = UserProfile.sample
    @State private var todayWorkout: WorkoutPlan? = WorkoutPlan.sampleWorkouts.first
    @State private var dietPlan = DietPlan.samplePlan
    @State private var showingQuickStart = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header with greeting
                    headerSection
                    
                    // Today's Stats Ring
                    statsRingSection
                    
                    // Quick Start Button
                    quickStartButton
                    
                    // Today's Workout Card
                    if let workout = todayWorkout {
                        todayWorkoutCard(workout)
                    }
                    
                    // Nutrition Summary
                    nutritionSummaryCard
                    
                    // Recent Activity
                    recentActivitySection
                }
                .padding()
            }
            .background(
                LinearGradient(
                    colors: [Color.black, Color(red: 0.05, green: 0.05, blue: 0.15)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .navigationTitle("")
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(userProfile.name)
                    .font(.title.bold())
                    .foregroundStyle(.white)
            }
            Spacer()
            
            Image(systemName: userProfile.avatarSystemName)
                .font(.system(size: 45))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .padding(.vertical)
    }
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<21: return "Good Evening"
        default: return "Good Night"
        }
    }
    
    // MARK: - Stats Ring Section
    private var statsRingSection: some View {
        HStack(spacing: 15) {
            StatRingView(
                title: "Calories",
                value: dietPlan.totalCalories,
                target: dietPlan.dailyCalorieTarget,
                color: .orange,
                icon: "flame.fill"
            )
            
            StatRingView(
                title: "Protein",
                value: dietPlan.totalProtein,
                target: dietPlan.proteinTarget,
                color: .red,
                icon: "fish.fill",
                unit: "g"
            )
            
            StatRingView(
                title: "Water",
                value: 6,
                target: 8,
                color: .blue,
                icon: "drop.fill",
                unit: "cups"
            )
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
    
    // MARK: - Quick Start Button
    private var quickStartButton: some View {
        Button(action: { showingQuickStart = true }) {
            HStack {
                Image(systemName: "play.fill")
                    .font(.title2)
                Text("Quick Start Workout")
                    .font(.headline)
                Spacer()
                Image(systemName: "chevron.right")
            }
            .foregroundStyle(.white)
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
        .sheet(isPresented: $showingQuickStart) {
            ActiveWorkoutView(workout: todayWorkout ?? WorkoutPlan.sampleWorkouts.first!)
        }
    }
    
    // MARK: - Today's Workout Card
    private func todayWorkoutCard(_ workout: WorkoutPlan) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's Workout")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(workout.difficulty.displayName)
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(workout.difficulty.color.opacity(0.2))
                    .foregroundStyle(workout.difficulty.color)
                    .clipShape(Capsule())
            }
            
            Text(workout.name)
                .font(.title2.bold())
                .foregroundStyle(.white)
            
            HStack(spacing: 20) {
                Label("\(workout.exercises.count) exercises", systemImage: "dumbbell.fill")
                Label("\(workout.estimatedDuration) min", systemImage: "clock.fill")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
            
            // Exercise preview
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(workout.exercises.prefix(4)) { exercise in
                        ExercisePreviewChip(exercise: exercise)
                    }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
    
    // MARK: - Nutrition Summary
    private var nutritionSummaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Nutrition Today")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Spacer()
                NavigationLink {
                    DietPlanView()
                } label: {
                    Text("See All")
                        .font(.subheadline)
                        .foregroundStyle(.blue)
                }
            }
            
            HStack(spacing: 20) {
                MacroProgressView(
                    name: "Carbs",
                    value: dietPlan.totalCarbs,
                    target: dietPlan.carbsTarget,
                    color: .orange
                )
                MacroProgressView(
                    name: "Protein",
                    value: dietPlan.totalProtein,
                    target: dietPlan.proteinTarget,
                    color: .red
                )
                MacroProgressView(
                    name: "Fat",
                    value: dietPlan.totalFat,
                    target: dietPlan.fatTarget,
                    color: .yellow
                )
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
    
    // MARK: - Recent Activity
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Activity")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            ForEach(0..<3) { index in
                HStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.green, .blue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 40, height: 40)
                        .overlay {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.white)
                                .font(.headline)
                        }
                    
                    VStack(alignment: .leading) {
                        Text("Completed \(WorkoutPlan.sampleWorkouts[index % 3].name)")
                            .font(.subheadline.bold())
                            .foregroundStyle(.white)
                        Text("\(index + 1) days ago · 45 min")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(.vertical, 8)
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}

// MARK: - Supporting Views
struct StatRingView: View {
    let title: String
    let value: Int
    let target: Int
    let color: Color
    let icon: String
    var unit: String = ""
    
    private var progress: Double {
        min(Double(value) / Double(target), 1.0)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 8)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.spring, value: progress)
                
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)
            }
            .frame(width: 70, height: 70)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("\(value)\(unit.isEmpty ? "" : unit)")
                .font(.subheadline.bold())
                .foregroundStyle(.white)
        }
    }
}

struct ExercisePreviewChip: View {
    let exercise: Exercise
    
    var body: some View {
        VStack {
            Image(systemName: exercise.imageSystemName)
                .font(.title2)
                .foregroundStyle(.blue)
            Text(exercise.name)
                .font(.caption)
                .foregroundStyle(.white)
                .lineLimit(1)
        }
        .frame(width: 80)
        .padding(.vertical, 12)
        .background(Color.blue.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct MacroProgressView: View {
    let name: String
    let value: Int
    let target: Int
    let color: Color
    
    private var progress: Double {
        min(Double(value) / Double(target), 1.0)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(name)
                .font(.caption)
                .foregroundStyle(.secondary)
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color.opacity(0.2))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geo.size.width * progress)
                }
            }
            .frame(height: 8)
            
            Text("\(value)/\(target)g")
                .font(.caption2)
                .foregroundStyle(.white)
        }
    }
}

#Preview {
    DashboardView()
        .preferredColorScheme(.dark)
}
