// ProfileView.swift
// User profile and settings

import SwiftUI

struct ProfileView: View {
    @State private var profile = UserProfile.sample
    @State private var showingEditProfile = false
    @State private var showingSettings = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    profileHeader
                    statsSection
                    goalsSection
                    bodyMetricsSection
                    settingsSection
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
            .navigationTitle("Profile")
            .sheet(isPresented: $showingEditProfile) {
                EditProfileView(profile: $profile)
            }
        }
    }
    
    private var profileHeader: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 100, height: 100)
                Image(systemName: profile.avatarSystemName)
                    .font(.system(size: 50))
                    .foregroundStyle(.white)
            }
            
            Text(profile.name)
                .font(.title.bold())
                .foregroundStyle(.white)
            
            if let email = profile.email {
                Text(email)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Button("Edit Profile") { showingEditProfile = true }
                .font(.subheadline.bold())
                .foregroundStyle(.blue)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
    
    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your Stats").font(.headline).foregroundStyle(.secondary)
            
            HStack(spacing: 16) {
                StatCard(title: "Workouts", value: "24", icon: "dumbbell.fill", color: .blue)
                StatCard(title: "Streak", value: "7 days", icon: "flame.fill", color: .orange)
                StatCard(title: "Calories", value: "12.4k", icon: "bolt.fill", color: .green)
            }
        }
    }
    
    private var goalsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Fitness Goal").font(.headline).foregroundStyle(.secondary)
            
            HStack {
                Image(systemName: profile.fitnessGoal.icon)
                    .font(.title2)
                    .foregroundStyle(profile.fitnessGoal.color)
                    .frame(width: 44, height: 44)
                    .background(profile.fitnessGoal.color.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                
                VStack(alignment: .leading) {
                    Text(profile.fitnessGoal.displayName)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("Activity: \(profile.activityLevel.displayName)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
    }
    
    private var bodyMetricsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Body Metrics").font(.headline).foregroundStyle(.secondary)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                MetricCard(title: "Height", value: profile.height != nil ? "\(Int(profile.height!)) cm" : "--", icon: "ruler")
                MetricCard(title: "Weight", value: profile.weight != nil ? "\(Int(profile.weight!)) kg" : "--", icon: "scalemass")
                MetricCard(title: "BMI", value: profile.bmi != nil ? String(format: "%.1f", profile.bmi!) : "--", icon: "heart.text.square")
                MetricCard(title: "Daily Cal", value: profile.recommendedCalories != nil ? "\(profile.recommendedCalories!)" : "--", icon: "flame")
            }
        }
    }
    
    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Settings").font(.headline).foregroundStyle(.secondary)
            
            VStack(spacing: 0) {
                SettingsRow(icon: "bell.fill", title: "Notifications", color: .red)
                Divider().background(Color.gray.opacity(0.3))
                SettingsRow(icon: "gearshape.fill", title: "Preferences", color: .gray)
                Divider().background(Color.gray.opacity(0.3))
                SettingsRow(icon: "questionmark.circle.fill", title: "Help & Support", color: .blue)
                Divider().background(Color.gray.opacity(0.3))
                SettingsRow(icon: "info.circle.fill", title: "About", color: .purple)
            }
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(value)
                .font(.headline)
                .foregroundStyle(.white)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.blue)
            VStack(alignment: .leading) {
                Text(title).font(.caption).foregroundStyle(.secondary)
                Text(value).font(.headline).foregroundStyle(.white)
            }
            Spacer()
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 30)
            Text(title).foregroundStyle(.white)
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(.secondary)
        }
        .padding()
    }
}

struct EditProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var profile: UserProfile
    
    @State private var name: String = ""
    @State private var height: String = ""
    @State private var weight: String = ""
    @State private var selectedGoal: FitnessGoal = .buildMuscle
    @State private var selectedActivity: ActivityLevel = .moderate
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Personal Info") {
                    TextField("Name", text: $name)
                    TextField("Height (cm)", text: $height).keyboardType(.numberPad)
                    TextField("Weight (kg)", text: $weight).keyboardType(.decimalPad)
                }
                
                Section("Fitness Goal") {
                    Picker("Goal", selection: $selectedGoal) {
                        ForEach(FitnessGoal.allCases) { goal in
                            Text(goal.displayName).tag(goal)
                        }
                    }
                }
                
                Section("Activity Level") {
                    Picker("Activity", selection: $selectedActivity) {
                        ForEach(ActivityLevel.allCases) { level in
                            Text(level.displayName).tag(level)
                        }
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveProfile(); dismiss() }
                }
            }
            .onAppear {
                name = profile.name
                height = profile.height != nil ? "\(Int(profile.height!))" : ""
                weight = profile.weight != nil ? "\(Int(profile.weight!))" : ""
                selectedGoal = profile.fitnessGoal
                selectedActivity = profile.activityLevel
            }
        }
    }
    
    private func saveProfile() {
        profile.name = name
        profile.height = Double(height)
        profile.weight = Double(weight)
        profile.fitnessGoal = selectedGoal
        profile.activityLevel = selectedActivity
    }
}

#Preview { ProfileView().preferredColorScheme(.dark) }
