// WorkoutBuilderView.swift
// Create custom workout plans

import SwiftUI

struct WorkoutBuilderView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var workoutName = ""
    @State private var workoutDescription = ""
    @State private var selectedCategory: WorkoutCategory = .fullBody
    @State private var selectedDifficulty: Difficulty = .intermediate
    @State private var selectedDays: Set<WeekDay> = []
    @State private var selectedExercises: [Exercise] = []
    @State private var showingExerciseLibrary = false
    
    var isValid: Bool {
        !workoutName.isEmpty && !selectedExercises.isEmpty
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Basic Info Section
                    basicInfoSection
                    
                    // Category & Difficulty
                    categoryDifficultySection
                    
                    // Schedule
                    scheduleSection
                    
                    // Exercises
                    exercisesSection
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
            .navigationTitle("Create Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveWorkout() }
                        .disabled(!isValid)
                }
            }
            .sheet(isPresented: $showingExerciseLibrary) {
                ExerciseLibraryView(selectedExercises: $selectedExercises)
            }
        }
    }
    
    // MARK: - Basic Info
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Basic Info")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            TextField("Workout Name", text: $workoutName)
                .textFieldStyle(CustomTextFieldStyle())
            
            TextField("Description (optional)", text: $workoutDescription, axis: .vertical)
                .lineLimit(3...5)
                .textFieldStyle(CustomTextFieldStyle())
        }
    }
    
    // MARK: - Category & Difficulty
    private var categoryDifficultySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Category")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(WorkoutCategory.allCases) { category in
                        Button {
                            selectedCategory = category
                        } label: {
                            VStack(spacing: 8) {
                                Image(systemName: category.icon)
                                    .font(.title2)
                                Text(category.displayName)
                                    .font(.caption)
                            }
                            .frame(width: 80, height: 70)
                            .background(selectedCategory == category ? category.color : Color.gray.opacity(0.2))
                            .foregroundStyle(selectedCategory == category ? .white : .secondary)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
            }
            
            Text("Difficulty")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            HStack(spacing: 10) {
                ForEach(Difficulty.allCases) { difficulty in
                    Button {
                        selectedDifficulty = difficulty
                    } label: {
                        Text(difficulty.displayName)
                            .font(.subheadline.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(selectedDifficulty == difficulty ? difficulty.color : Color.gray.opacity(0.2))
                            .foregroundStyle(selectedDifficulty == difficulty ? .white : .secondary)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
    }
    
    // MARK: - Schedule Section
    private var scheduleSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Schedule")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            HStack(spacing: 8) {
                ForEach(WeekDay.allCases) { day in
                    Button {
                        if selectedDays.contains(day) {
                            selectedDays.remove(day)
                        } else {
                            selectedDays.insert(day)
                        }
                    } label: {
                        Text(String(day.shortName.prefix(1)))
                            .font(.headline)
                            .frame(width: 40, height: 40)
                            .background(selectedDays.contains(day) ? Color.blue : Color.gray.opacity(0.2))
                            .foregroundStyle(selectedDays.contains(day) ? .white : .secondary)
                            .clipShape(Circle())
                    }
                }
            }
        }
    }
    
    // MARK: - Exercises Section
    private var exercisesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Exercises")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    showingExerciseLibrary = true
                } label: {
                    Label("Add", systemImage: "plus.circle.fill")
                        .foregroundStyle(.blue)
                }
            }
            
            if selectedExercises.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "dumbbell.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text("No exercises added yet")
                        .foregroundStyle(.secondary)
                    Button("Add Exercises") {
                        showingExerciseLibrary = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
            } else {
                ForEach(Array(selectedExercises.enumerated()), id: \.element.id) { index, exercise in
                    HStack {
                        Text("\(index + 1)")
                            .font(.caption.bold())
                            .frame(width: 24, height: 24)
                            .background(Color.blue)
                            .foregroundStyle(.white)
                            .clipShape(Circle())
                        
                        Image(systemName: exercise.imageSystemName)
                            .foregroundStyle(.blue)
                        
                        VStack(alignment: .leading) {
                            Text(exercise.name)
                                .font(.subheadline.bold())
                                .foregroundStyle(.white)
                            Text("\(exercise.sets) × \(exercise.reps)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        
                        Spacer()
                        
                        Button {
                            selectedExercises.remove(at: index)
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.red)
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }
    
    // MARK: - Save
    private func saveWorkout() {
        let workout = WorkoutPlan(
            name: workoutName,
            description: workoutDescription,
            exercises: selectedExercises,
            scheduledDays: Array(selectedDays),
            difficulty: selectedDifficulty,
            category: selectedCategory
        )
        // TODO: Save to Core Data
        print("Saving workout: \(workout.name)")
        dismiss()
    }
}

// MARK: - Exercise Library
struct ExerciseLibraryView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedExercises: [Exercise]
    
    @State private var searchText = ""
    @State private var selectedMuscleGroup: MuscleGroup?
    
    let allExercises = Exercise.sampleExercises
    
    var filteredExercises: [Exercise] {
        allExercises.filter { exercise in
            let matchesSearch = searchText.isEmpty ||
                exercise.name.localizedCaseInsensitiveContains(searchText)
            let matchesMuscle = selectedMuscleGroup == nil ||
                exercise.muscleGroups.contains(selectedMuscleGroup!)
            return matchesSearch && matchesMuscle
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Muscle Group Filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            Button {
                                selectedMuscleGroup = nil
                            } label: {
                                Text("All")
                                    .font(.subheadline.bold())
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(selectedMuscleGroup == nil ? Color.blue : Color.gray.opacity(0.2))
                                    .foregroundStyle(selectedMuscleGroup == nil ? .white : .secondary)
                                    .clipShape(Capsule())
                            }
                            
                            ForEach(MuscleGroup.allCases.prefix(8)) { muscle in
                                Button {
                                    selectedMuscleGroup = muscle
                                } label: {
                                    Text(muscle.displayName)
                                        .font(.subheadline.bold())
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(selectedMuscleGroup == muscle ? Color.blue : Color.gray.opacity(0.2))
                                        .foregroundStyle(selectedMuscleGroup == muscle ? .white : .secondary)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Exercise List
                    LazyVStack(spacing: 12) {
                        ForEach(filteredExercises) { exercise in
                            ExerciseSelectionRow(
                                exercise: exercise,
                                isSelected: selectedExercises.contains(exercise)
                            ) {
                                if selectedExercises.contains(exercise) {
                                    selectedExercises.removeAll { $0.id == exercise.id }
                                } else {
                                    selectedExercises.append(exercise)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .background(
                LinearGradient(
                    colors: [Color.black, Color(red: 0.05, green: 0.05, blue: 0.15)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Exercise Library")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search exercises...")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done (\(selectedExercises.count))") { dismiss() }
                }
            }
        }
    }
}

struct ExerciseSelectionRow: View {
    let exercise: Exercise
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: exercise.imageSystemName)
                    .font(.title2)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                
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
                    Text(exercise.muscleGroups.map { $0.displayName }.joined(separator: ", "))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isSelected ? .green : .secondary)
            }
            .padding()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
    }
}

// MARK: - Custom Text Field Style
struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
            .foregroundStyle(.white)
    }
}

#Preview {
    WorkoutBuilderView()
        .preferredColorScheme(.dark)
}
