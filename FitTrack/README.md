# FitTrack - iOS Fitness App

A comprehensive iOS fitness application with custom workout planning, diet tracking, and AI-powered camera movement monitoring.

## Features

- **Custom Workout Plans**: Create, save, and execute personalized workouts
- **Diet Tracking**: Meal planning with calorie and macro monitoring
- **AI Coach**: Real-time pose detection for rep counting and form feedback
- **Profile Management**: Track progress, BMI, and fitness goals

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Physical iOS device (for camera features)

## Getting Started

### Option 1: Open in Xcode (Recommended)

1. Open Xcode
2. File → Open → Navigate to `/Users/monk/Downloads/Codebase/FitTrack`
3. Select `FitTrack` folder
4. Xcode will automatically detect the Swift files

### Option 2: Create New Xcode Project

Since the project files need proper UUIDs, the easiest way is:

1. Open Xcode
2. Create new project → iOS → App
3. Product Name: `FitTrack`
4. Interface: SwiftUI
5. Storage: Core Data (optional)
6. Replace the generated files with files from `FitTrack/` folder

### Running the App

1. Select target device (iPhone 15 Simulator or physical device)
2. Press ⌘+R to build and run
3. For camera features, use a physical device

## Project Structure

```
FitTrack/
├── App/
│   ├── FitTrackApp.swift       # App entry point
│   └── ContentView.swift       # Tab navigation
├── Models/
│   ├── Workout.swift           # Workout & Exercise models
│   ├── DietPlan.swift          # Diet & Nutrition models
│   └── UserProfile.swift       # User profile model
├── Views/
│   ├── Dashboard/
│   │   └── DashboardView.swift # Main home screen
│   ├── Workout/
│   │   ├── WorkoutListView.swift
│   │   ├── WorkoutBuilderView.swift
│   │   └── ActiveWorkoutView.swift
│   ├── Diet/
│   │   └── DietPlanView.swift
│   ├── Camera/
│   │   └── CameraWorkoutView.swift
│   └── Profile/
│       └── ProfileView.swift
├── Services/
│   └── PoseDetectionService.swift  # Vision framework integration
└── Resources/
    └── Assets.xcassets/
```

## Camera Permissions

The app requires camera access for the AI Coach feature. Add to Info.plist:
```xml
<key>NSCameraUsageDescription</key>
<string>FitTrack uses the camera to track your exercise form.</string>
```

## Supported Exercises for AI Tracking

| Exercise | Detection | Form Analysis |
|----------|-----------|---------------|
| Squats | ✅ | Knee angle, depth |
| Push-ups | ✅ | Elbow angle, ROM |
| Lunges | ✅ | Knee position |
| Plank | ✅ | Body alignment |

## Tech Stack

- SwiftUI
- Vision Framework (Pose Detection)
- AVFoundation (Camera)
- Core Data (Persistence)
- Swift Charts

## License

MIT License
