// WorkoutListView.swift
// Browse and manage workout plans

import SwiftUI

struct WorkoutListView: View {
    @State private var workouts = WorkoutPlan.sampleWorkouts
    @State private var searchText = ""
    @State private var selectedCategory: WorkoutCategory?
    @State private var showingBuilder = false
    
    var filteredWorkouts: [WorkoutPlan] {
        workouts.filter { workout in
            let matchesSearch = searchText.isEmpty || 
                workout.name.localizedCaseInsensitiveContains(searchText)
            let matchesCategory = selectedCategory == nil || 
                workout.category == selectedCategory
            return matchesSearch && matchesCategory
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Category Filter
                    categoryFilter
                    
                    // Workout Cards
                    LazyVStack(spacing: 16) {
                        ForEach(filteredWorkouts) { workout in
                            NavigationLink {
                                WorkoutDetailView(workout: workout)
                            } label: {
                                WorkoutCardView(workout: workout)
                            }
                        }
                    }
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
            .navigationTitle("Workouts")
            .searchable(text: $searchText, prompt: "Search workouts...")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingBuilder = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(.blue)
                    }
                }
            }
            .sheet(isPresented: $showingBuilder) {
                WorkoutBuilderView()
            }
        }
    }
    
    // MARK: - Category Filter
    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                CategoryChip(
                    title: "All",
                    icon: "square.grid.2x2.fill",
                    isSelected: selectedCategory == nil,
                    color: .blue
                ) {
                    selectedCategory = nil
                }
                
                ForEach(WorkoutCategory.allCases) { category in
                    CategoryChip(
                        title: category.displayName,
                        icon: category.icon,
                        isSelected: selectedCategory == category,
                        color: category.color
                    ) {
                        selectedCategory = category
                    }
                }
            }
        }
    }
}

// MARK: - Workout Card
struct WorkoutCardView: View {
    let workout: WorkoutPlan
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: workout.category.icon)
                    .font(.title2)
                    .foregroundStyle(workout.category.color)
                    .frame(width: 44, height: 44)
                    .background(workout.category.color.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                
                VStack(alignment: .leading) {
                    Text(workout.name)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text(workout.category.displayName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text(workout.difficulty.displayName)
                        .font(.caption.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(workout.difficulty.color.opacity(0.2))
                        .foregroundStyle(workout.difficulty.color)
                        .clipShape(Capsule())
                }
            }
            
            // Stats
            HStack(spacing: 20) {
                Label("\(workout.exercises.count) exercises", systemImage: "list.bullet")
                Label("\(workout.estimatedDuration) min", systemImage: "clock")
                Spacer()
                Image(systemName: "chevron.right")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
            
            // Schedule
            if !workout.scheduledDays.isEmpty {
                HStack(spacing: 8) {
                    ForEach(WeekDay.allCases) { day in
                        Text(String(day.shortName.prefix(1)))
                            .font(.caption.bold())
                            .frame(width: 28, height: 28)
                            .background(
                                workout.scheduledDays.contains(day) 
                                    ? workout.category.color 
                                    : Color.gray.opacity(0.3)
                            )
                            .foregroundStyle(
                                workout.scheduledDays.contains(day) 
                                    ? .white 
                                    : .secondary
                            )
                            .clipShape(Circle())
                    }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}

// MARK: - Category Chip
struct CategoryChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                Text(title)
            }
            .font(.subheadline.bold())
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(isSelected ? color : Color.gray.opacity(0.2))
            .foregroundStyle(isSelected ? .white : .secondary)
            .clipShape(Capsule())
        }
    }
}

// MARK: - Workout Detail View
struct WorkoutDetailView: View {
    let workout: WorkoutPlan
    @State private var showingActiveWorkout = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header Card
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(workout.category.displayName)
                            .font(.subheadline.bold())
                            .foregroundStyle(workout.category.color)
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
                        .font(.title.bold())
                        .foregroundStyle(.white)
                    
                    if !workout.description.isEmpty {
                        Text(workout.description)
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack(spacing: 30) {
                        StatView(icon: "dumbbell.fill", value: "\(workout.exercises.count)", label: "Exercises")
                        StatView(icon: "clock.fill", value: "\(workout.estimatedDuration)", label: "Minutes")
                        StatView(icon: "flame.fill", value: "~\(workout.exercises.count * 50)", label: "Calories")
                    }
                    .padding(.top)
                }
                .padding()
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
                
                // Start Button
                Button(action: { showingActiveWorkout = true }) {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("Start Workout")
                            .font(.headline)
                    }
                    .foregroundStyle(.white)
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
                
                // Exercises List
                VStack(alignment: .leading, spacing: 12) {
                    Text("Exercises")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    
                    ForEach(Array(workout.exercises.enumerated()), id: \.element.id) { index, exercise in
                        ExerciseRowView(exercise: exercise, index: index + 1)
                    }
                }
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
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showingActiveWorkout) {
            ActiveWorkoutView(workout: workout)
        }
    }
}

struct StatView: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.blue)
            Text(value)
                .font(.title3.bold())
                .foregroundStyle(.white)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

struct ExerciseRowView: View {
    let exercise: Exercise
    let index: Int
    
    var body: some View {
        HStack(spacing: 16) {
            Text("\(index)")
                .font(.headline)
                .frame(width: 30, height: 30)
                .background(Color.blue.opacity(0.2))
                .foregroundStyle(.blue)
                .clipShape(Circle())
            
            Image(systemName: exercise.imageSystemName)
                .font(.title2)
                .frame(width: 44, height: 44)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(exercise.name)
                        .font(.headline)
                        .foregroundStyle(.white)
                    if exercise.isSupportsCamera {
                        Image(systemName: "camera.fill")
                            .font(.caption)
                            .foregroundStyle(.green)
                    }
                }
                Text("\(exercise.sets) sets × \(exercise.reps) reps")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            if let weight = exercise.weight {
                Text("\(Int(weight))kg")
                    .font(.subheadline.bold())
                    .foregroundStyle(.orange)
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    WorkoutListView()
        .preferredColorScheme(.dark)
}
