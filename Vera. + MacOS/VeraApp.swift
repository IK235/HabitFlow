import SwiftUI
import SwiftData

@main
struct VeraApp: App {
    @State private var hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Habit.self,
            HabitCompletion.self,
        ])
        
        // Use local storage only (no CloudKit)
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )

        do {
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            Group {
                if !hasCompletedOnboarding {
                    OnboardingView(onboardingCompleted: $hasCompletedOnboarding)
                } else {
                    MainTabView()
                }
            }
            .preferredColorScheme(.dark)
            .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in
                let newValue = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
                if newValue != hasCompletedOnboarding {
                    print("🏠 Onboarding completion changed: \(hasCompletedOnboarding) → \(newValue)")
                    hasCompletedOnboarding = newValue
                }
            }
        }
        .modelContainer(sharedModelContainer)
    }
    
}

struct LoadingView: View {
    @State private var animateGradient = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.backgroundPrimary,
                    Color.primary.opacity(0.1),
                    Color.backgroundPrimary
                ],
                startPoint: animateGradient ? .topLeading : .bottomTrailing,
                endPoint: animateGradient ? .bottomTrailing : .topLeading
            )
            .animation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true), value: animateGradient)
            .ignoresSafeArea()
            
            VStack(spacing: LayoutConstants.spacingXL) {
                VeraLogoWithText(size: .large, animated: true, showSubtitle: false)
                
                ProgressView()
                    .tint(Color.accent)
                    .scaleEffect(1.2)
            }
        }
        .onAppear {
            animateGradient = true
        }
    }
}