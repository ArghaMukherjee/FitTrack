// ContentView.swift
// Main tab navigation for FitTrack

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            WorkoutListView()
                .tabItem {
                    Label("Workouts", systemImage: "dumbbell.fill")
                }
                .tag(1)
            
            DietPlanView()
                .tabItem {
                    Label("Diet", systemImage: "fork.knife")
                }
                .tag(2)
            
            CameraWorkoutView()
                .tabItem {
                    Label("AI Coach", systemImage: "camera.fill")
                }
                .tag(3)
            
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(4)
        }
        .tint(Color("AccentBlue"))
    }
}

#Preview {
    ContentView()
}
