import SwiftUI

struct CompletionCelebrationView: View {
    @Binding var isPresented: Bool
    @ObservedObject private var habitManager = HabitManager.shared
    
    @State private var showConfetti = false
    
    private var completionPercentage: Double {
        habitManager.todayCompletionPercentage
    }
    
    private var totalCompleted: Int {
        habitManager.completedTodayHabits.count
    }
    
    private var longestStreak: Int {
        habitManager.longestCurrentStreak
    }
    
    var body: some View {
        ZStack {
            // Background
            Color.black.opacity(0.8)
                .ignoresSafeArea()
                .onTapGesture {
                    dismissView()
                }
            
            VStack(spacing: LayoutConstants.spacingL) {
                // Celebration Header
                VStack(spacing: LayoutConstants.spacingM) {
                    // Animated Check
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.secondary, Color.primary],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 100, height: 100)
                            .scaleEffect(showConfetti ? 1.2 : 1.0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.6), value: showConfetti)
                        
                        Image(systemName: "checkmark")
                            .font(.system(size: 40, weight: .bold))
                            .foregroundColor(.black)
                            .scaleEffect(showConfetti ? 1.0 : 0.0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.2), value: showConfetti)
                    }
                    
                    VStack(spacing: LayoutConstants.spacingS) {
                        Text("Perfect Day! 🎉")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                        
                        Text("You completed all \(totalCompleted) habits today! Keep up the amazing work.")
                            .font(.body)
                            .foregroundColor(.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                }
                
                // Stats Card
                VStack(spacing: LayoutConstants.spacingM) {
                    HStack(spacing: LayoutConstants.spacingL) {
                        StatItem(
                            icon: "flame.fill",
                            value: "\(longestStreak)",
                            label: "Day Streak",
                            color: .accent
                        )
                        
                        Divider()
                            .frame(height: 40)
                            .background(Color.textTertiary.opacity(0.3))
                        
                        StatItem(
                            icon: "target",
                            value: "\(totalCompleted)",
                            label: "Completed",
                            color: .secondary
                        )
                        
                        Divider()
                            .frame(height: 40)
                            .background(Color.textTertiary.opacity(0.3))
                        
                        StatItem(
                            icon: "star.fill",
                            value: "100%",
                            label: "Success",
                            color: .primary
                        )
                    }
                    .padding(LayoutConstants.spacingL)
                    .background(Color.surfacePrimary)
                    .cornerRadius(LayoutConstants.cornerRadiusLarge)
                }
                
                // Simple Close Button
                Button("Awesome!") {
                    dismissView()
                }
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    LinearGradient(
                        colors: [Color.secondary, Color.accent],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(LayoutConstants.cornerRadiusLarge)
            }
            .padding(LayoutConstants.horizontalMargin)
            .background(Color.backgroundPrimary)
            .cornerRadius(LayoutConstants.cornerRadiusLarge)
            .padding(LayoutConstants.horizontalMargin)
            .scaleEffect(showConfetti ? 1.0 : 0.8)
            .opacity(showConfetti ? 1.0 : 0.0)
            .animation(.spring(response: 0.5, dampingFraction: 0.8), value: showConfetti)
        }
        .onAppear {
            withAnimation {
                showConfetti = true
            }
            
            // Success haptic
            HapticManager.shared.celebration()
        }
    }
    
    private func dismissView() {
        withAnimation(.easeInOut(duration: 0.3)) {
            showConfetti = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            isPresented = false
        }
    }
}

struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: LayoutConstants.spacingXS) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.textPrimary)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}


#Preview {
    CompletionCelebrationView(isPresented: .constant(true))
        .preferredColorScheme(.dark)
}