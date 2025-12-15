// DietPlanView.swift
// Diet planning and meal tracking

import SwiftUI
import Charts

struct DietPlanView: View {
    @State private var dietPlan = DietPlan.samplePlan
    @State private var selectedDate = Date()
    @State private var showingMealBuilder = false
    @State private var showingFoodDatabase = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Calorie Summary Card
                    calorieSummaryCard
                    
                    // Macro Distribution
                    macroDistributionCard
                    
                    // Meals List
                    mealsList
                    
                    // Add Meal Button
                    addMealButton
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
            .navigationTitle("Nutrition")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingFoodDatabase = true
                    } label: {
                        Image(systemName: "magnifyingglass")
                    }
                }
            }
            .sheet(isPresented: $showingMealBuilder) {
                MealBuilderView()
            }
            .sheet(isPresented: $showingFoodDatabase) {
                FoodDatabaseView()
            }
        }
    }
    
    // MARK: - Calorie Summary
    private var calorieSummaryCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Today's Calories")
                    .font(.headline)
                    .foregroundColor(.secondary)
                Spacer()
                Text(selectedDate, format: .dateTime.weekday(.wide).month().day())
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack(alignment: .bottom, spacing: 8) {
                Text("\(dietPlan.totalCalories)")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("/ \(dietPlan.dailyCalorieTarget)")
                    .font(.title3)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 8)
            }
            
            // Calorie Progress Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.2))
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                colors: calorieProgressColors,
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * dietPlan.calorieProgress)
                }
            }
            .frame(height: 12)
            
            // Remaining
            HStack {
                Image(systemName: caloriesRemaining >= 0 ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .foregroundColor(caloriesRemaining >= 0 ? .green : .red)
                Text("\(abs(caloriesRemaining)) kcal \(caloriesRemaining >= 0 ? "remaining" : "over")")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
    
    private var caloriesRemaining: Int {
        dietPlan.dailyCalorieTarget - dietPlan.totalCalories
    }
    
    private var calorieProgressColors: [Color] {
        if dietPlan.calorieProgress < 0.8 {
            return [.green, .blue]
        } else if dietPlan.calorieProgress < 1.0 {
            return [.orange, .yellow]
        } else {
            return [.red, .orange]
        }
    }
    
    // MARK: - Macro Distribution
    private var macroDistributionCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Macros")
                .font(.headline)
                .foregroundColor(.secondary)
            
            HStack(spacing: 20) {
                MacroRingView(
                    name: "Protein",
                    value: dietPlan.totalProtein,
                    target: dietPlan.proteinTarget,
                    color: .red,
                    icon: "fish.fill"
                )
                
                MacroRingView(
                    name: "Carbs",
                    value: dietPlan.totalCarbs,
                    target: dietPlan.carbsTarget,
                    color: .orange,
                    icon: "leaf.fill"
                )
                
                MacroRingView(
                    name: "Fat",
                    value: dietPlan.totalFat,
                    target: dietPlan.fatTarget,
                    color: .yellow,
                    icon: "drop.fill"
                )
            }
            
            // Macro Breakdown Chart - iOS 17+ only
            if #available(iOS 17.0, *) {
                Chart {
                    SectorMark(
                        angle: .value("Protein", dietPlan.totalProtein * 4),
                        innerRadius: .ratio(0.6),
                        angularInset: 2
                    )
                    .foregroundStyle(.red.gradient)
                    .cornerRadius(4)
                    
                    SectorMark(
                        angle: .value("Carbs", dietPlan.totalCarbs * 4),
                        innerRadius: .ratio(0.6),
                        angularInset: 2
                    )
                    .foregroundStyle(.orange.gradient)
                    .cornerRadius(4)
                    
                    SectorMark(
                        angle: .value("Fat", dietPlan.totalFat * 9),
                        innerRadius: .ratio(0.6),
                        angularInset: 2
                    )
                    .foregroundStyle(.yellow.gradient)
                    .cornerRadius(4)
                }
                .frame(height: 120)
            } else {
                // Fallback for iOS 15
                HStack(spacing: 0) {
                    let total = Double(dietPlan.totalProtein * 4 + dietPlan.totalCarbs * 4 + dietPlan.totalFat * 9)
                    if total > 0 {
                        Rectangle()
                            .fill(Color.red)
                            .frame(width: CGFloat(dietPlan.totalProtein * 4) / CGFloat(total) * 200)
                        Rectangle()
                            .fill(Color.orange)
                            .frame(width: CGFloat(dietPlan.totalCarbs * 4) / CGFloat(total) * 200)
                        Rectangle()
                            .fill(Color.yellow)
                            .frame(width: CGFloat(dietPlan.totalFat * 9) / CGFloat(total) * 200)
                    }
                }
                .frame(height: 20)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
    
    // MARK: - Meals List
    private var mealsList: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Meals")
                .font(.headline)
                .foregroundColor(.secondary)
            
            ForEach(dietPlan.meals) { meal in
                MealCardView(meal: meal)
            }
        }
    }
    
    // MARK: - Add Meal Button
    private var addMealButton: some View {
        Button {
            showingMealBuilder = true
        } label: {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text("Add Meal")
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                LinearGradient(
                    colors: [.green, .blue],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
}

// MARK: - Supporting Views
struct MacroRingView: View {
    let name: String
    let value: Int
    let target: Int
    let color: Color
    let icon: String
    
    private var progress: Double {
        min(Double(value) / Double(target), 1.0)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 6)
                
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                
                VStack(spacing: 2) {
                    Image(systemName: icon)
                        .font(.caption)
                        .foregroundColor(color)
                    Text("\(value)g")
                        .font(.caption2.bold())
                        .foregroundColor(.white)
                }
            }
            .frame(width: 60, height: 60)
            
            Text(name)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct MealCardView: View {
    let meal: Meal
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.spring()) {
                    isExpanded.toggle()
                }
            } label: {
                HStack {
                    Image(systemName: meal.mealType.icon)
                        .font(.title2)
                        .foregroundColor(.orange)
                        .frame(width: 44, height: 44)
                        .background(Color.orange.opacity(0.2))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    VStack(alignment: .leading) {
                        Text(meal.name)
                            .font(.headline)
                            .foregroundColor(.white)
                        Text(meal.mealType.displayName)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("\(meal.totalCalories)")
                            .font(.headline)
                            .foregroundColor(.white)
                        Text("kcal")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Image(systemName: "chevron.right")
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                        .foregroundColor(.secondary)
                }
            }
            
            if isExpanded {
                Divider()
                    .background(Color.gray.opacity(0.3))
                
                // Macros
                HStack(spacing: 20) {
                    MacroLabel(name: "Protein", value: meal.totalProtein, color: .red)
                    MacroLabel(name: "Carbs", value: meal.totalCarbs, color: .orange)
                    MacroLabel(name: "Fat", value: meal.totalFat, color: .yellow)
                }
                
                // Foods
                ForEach(meal.foods) { food in
                    HStack {
                        Text("•")
                            .foregroundColor(.secondary)
                        Text(food.name)
                            .font(.subheadline)
                            .foregroundColor(.white)
                        Spacer()
                        Text("\(food.calories) kcal")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

struct MacroLabel: View {
    let name: String
    let value: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text("\(value)g")
                .font(.subheadline.bold())
                .foregroundColor(color)
            Text(name)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Meal Builder
struct MealBuilderView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var mealName = ""
    @State private var mealType: MealType = .lunch
    @State private var selectedFoods: [FoodItem] = []
    @State private var showingFoodPicker = false
    
    var totalCalories: Int {
        selectedFoods.reduce(0) { $0 + $1.calories }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Meal Name
                    TextField("Meal Name", text: $mealName)
                        .textFieldStyle(CustomTextFieldStyle())
                    
                    // Meal Type Picker
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Meal Type")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(MealType.allCases) { type in
                                    Button {
                                        mealType = type
                                    } label: {
                                        VStack(spacing: 8) {
                                            Image(systemName: type.icon)
                                                .font(.title2)
                                            Text(type.displayName)
                                                .font(.caption)
                                        }
                                        .frame(width: 80, height: 70)
                                        .background(mealType == type ? Color.orange : Color.gray.opacity(0.2))
                                        .foregroundColor(mealType == type ? .white : .secondary)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                    }
                                }
                            }
                        }
                    }
                    
                    // Foods
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Foods")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            Spacer()
                            Button {
                                showingFoodPicker = true
                            } label: {
                                Label("Add", systemImage: "plus.circle.fill")
                                    .foregroundColor(.green)
                            }
                        }
                        
                        if selectedFoods.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "fork.knife")
                                    .font(.largeTitle)
                                    .foregroundColor(.secondary)
                                Text("No foods added")
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                        } else {
                            ForEach(selectedFoods) { food in
                                HStack {
                                    Image(systemName: food.category.icon)
                                        .foregroundColor(food.category.color)
                                    
                                    VStack(alignment: .leading) {
                                        Text(food.name)
                                            .font(.subheadline.bold())
                                            .foregroundColor(.white)
                                        Text(food.servingSize)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Text("\(food.calories) kcal")
                                        .font(.subheadline)
                                        .foregroundColor(.orange)
                                }
                                .padding()
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                    
                    // Total
                    if !selectedFoods.isEmpty {
                        HStack {
                            Text("Total Calories")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            Spacer()
                            Text("\(totalCalories)")
                                .font(.title2.bold())
                                .foregroundColor(.orange)
                            Text("kcal")
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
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
            .navigationTitle("Add Meal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        // Save meal
                        dismiss()
                    }
                    .disabled(mealName.isEmpty || selectedFoods.isEmpty)
                }
            }
            .sheet(isPresented: $showingFoodPicker) {
                FoodPickerView(selectedFoods: $selectedFoods)
            }
        }
    }
}

// MARK: - Food Database View
struct FoodDatabaseView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedCategory: FoodCategory?
    
    let allFoods = FoodItem.sampleFoods
    
    var filteredFoods: [FoodItem] {
        allFoods.filter { food in
            let matchesSearch = searchText.isEmpty ||
                food.name.localizedCaseInsensitiveContains(searchText)
            let matchesCategory = selectedCategory == nil ||
                food.category == selectedCategory
            return matchesSearch && matchesCategory
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Category Filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            CategoryPill(
                                name: "All",
                                isSelected: selectedCategory == nil
                            ) { selectedCategory = nil }
                            
                            ForEach(FoodCategory.allCases) { cat in
                                CategoryPill(
                                    name: cat.displayName,
                                    isSelected: selectedCategory == cat
                                ) { selectedCategory = cat }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Foods List
                    LazyVStack(spacing: 12) {
                        ForEach(filteredFoods) { food in
                            FoodItemRow(food: food)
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
            .navigationTitle("Food Database")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search foods...")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct CategoryPill: View {
    let name: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(name)
                .font(.subheadline.bold())
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.green : Color.gray.opacity(0.2))
                .foregroundColor(isSelected ? .white : .secondary)
                .clipShape(Capsule())
        }
    }
}

struct FoodItemRow: View {
    let food: FoodItem
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: food.category.icon)
                .font(.title2)
                .foregroundColor(food.category.color)
                .frame(width: 44, height: 44)
                .background(food.category.color.opacity(0.2))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(food.name)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(food.servingSize)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(food.calories)")
                    .font(.headline)
                    .foregroundColor(.white)
                Text("kcal")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Food Picker
struct FoodPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedFoods: [FoodItem]
    @State private var searchText = ""
    
    let allFoods = FoodItem.sampleFoods
    
    var filteredFoods: [FoodItem] {
        if searchText.isEmpty {
            return allFoods
        }
        return allFoods.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
    
    var body: some View {
        NavigationView {
            List(filteredFoods) { food in
                Button {
                    if !selectedFoods.contains(food) {
                        selectedFoods.append(food)
                    }
                } label: {
                    HStack {
                        Image(systemName: food.category.icon)
                            .foregroundColor(food.category.color)
                        
                        VStack(alignment: .leading) {
                            Text(food.name)
                                .foregroundColor(.white)
                            Text("\(food.calories) kcal")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        if selectedFoods.contains(food) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Select Foods")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done (\(selectedFoods.count))") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    DietPlanView()
        .preferredColorScheme(.dark)
}
