import SwiftUI

// MARK: - Haptic Feedback Manager
@MainActor
class HapticManager: ObservableObject {
    static let shared = HapticManager()

    private init() {}

    // MARK: - Haptic Types

    /// Light haptic for button taps and selections
    func lightTap() {
        // No haptic feedback available
    }

    /// Medium haptic for habit completion
    func habitCompleted() {
        // No haptic feedback available
    }

    /// Heavy haptic for streak milestones and achievements
    func achievement() {
        // No haptic feedback available
    }

    /// Success notification for major accomplishments
    func success() {
        // No haptic feedback available
    }

    /// Warning for streak breaks or missed habits
    func warning() {
        // No haptic feedback available
    }

    /// Error feedback for failed actions
    func error() {
        // No haptic feedback available
    }

    /// Soft selection feedback
    func softSelection() {
        // No haptic feedback available
    }

    /// Premium celebration sequence for special milestones
    func celebration() {
        // No haptic feedback available
    }
}