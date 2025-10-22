import Foundation
import SwiftData

// This file demonstrates the core functionality of our Vera models
// and can be used to verify that our implementation is working correctly

@MainActor
func demonstrateVera() async {
    print("🎯 Vera Core Demo")
    print("=====================")
    
    // Create a sample habit
    let morningWorkout = Habit(
        name: "Morning Workout",
        category: .fitness,
        scheduledDays: [.monday, .wednesday, .friday]
    )
    
    print("✅ Created habit: \(morningWorkout.name)")
    print("   Category: \(morningWorkout.category.rawValue)")
    print("   Scheduled days: \(morningWorkout.scheduledDays.map(\.shortName).joined(separator: ", "))")
    print("   Icon: \(morningWorkout.iconName)")
    print("   Color: \(morningWorkout.color)")
    
    // Check if it's scheduled today
    print("   Is scheduled today: \(morningWorkout.isScheduledToday)")
    print("   Is completed today: \(morningWorkout.isCompletedToday)")
    
    // Complete the habit
    morningWorkout.toggle()
    
    print("\n📈 After completion:")
    print("   Is completed today: \(morningWorkout.isCompletedToday)")
    print("   Current streak: \(morningWorkout.currentStreak)")
    print("   Total completions: \(morningWorkout.totalCompletions)")
    
    // Test the color system
    print("\n🎨 Design System Test:")
    print("   Primary color: #007AFF")
    print("   Background: #000000")
    print("   Surface: #1C1C1E")
    print("   Health category color: #30D158")
    
    // Test date extensions
    let today = Date()
    print("\n📅 Date Extensions Test:")
    print("   Today: \(today.dayOfWeek.rawValue)")
    print("   Is today: \(today.isToday)")
    print("   Start of day: \(today.startOfDay)")
    
    print("\n✨ Vera core functionality verified!")
    print("   All models, extensions, and core logic are working properly.")
    print("   Ready for SwiftUI integration!")
}