// FitTrackApp.swift
// Main entry point for FitTrack iOS Application

import SwiftUI

@main
struct FitTrackApp: App {
    @StateObject private var dataController = DataController()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, dataController.container.viewContext)
                .environmentObject(dataController)
                .preferredColorScheme(.dark)
        }
    }
}

// MARK: - Data Controller for Core Data
class DataController: ObservableObject {
    let container: NSPersistentContainer
    
    init() {
        container = NSPersistentContainer(name: "FitTrack")
        container.loadPersistentStores { description, error in
            if let error = error {
                print("Core Data failed to load: \(error.localizedDescription)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    func save() {
        let context = container.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Error saving context: \(error)")
            }
        }
    }
}

import CoreData
import Playgrounds

#Playground {
    struct AppUsageExampleView: View {
        var body: some View {
            FitTrackApp().body
        }
    }
}

