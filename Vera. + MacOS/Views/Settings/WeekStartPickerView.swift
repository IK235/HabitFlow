import SwiftUI

struct WeekStartPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedWeekStart: DayOfWeek
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: LayoutConstants.spacingL) {
                    // Header
                    VStack(spacing: LayoutConstants.spacingM) {
                        HStack {
                            Spacer()
                            VeraLogo(size: .medium)
                            Spacer()
                        }
                        
                        Text("Week Start Day")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                        
                        Text("Choose which day starts your week in statistics and charts")
                            .font(.subheadline)
                            .foregroundColor(.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    // Day Selection
                    VStack(spacing: LayoutConstants.spacingS) {
                        ForEach(DayOfWeek.allCases, id: \.self) { day in
                            WeekStartOption(
                                day: day,
                                isSelected: selectedWeekStart == day
                            ) {
                                selectedWeekStart = day
                                HapticManager.shared.lightTap()
                            }
                        }
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)
                .padding(.vertical, LayoutConstants.spacingL)
            }
            .background(Color.backgroundPrimary)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.textSecondary)
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        saveWeekStart()
                        dismiss()
                    }
                    .foregroundColor(.primary)
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    private func saveWeekStart() {
        UserDefaults.standard.set(selectedWeekStart.rawValue, forKey: "weekStartDay")
    }
}

struct WeekStartOption: View {
    let day: DayOfWeek
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            NotionCard {
                HStack {
                    Image(systemName: dayIcon)
                        .font(.title3)
                        .foregroundColor(isSelected ? .primary : .textSecondary)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(day.rawValue)
                            .font(.headline)
                            .fontWeight(.medium)
                            .foregroundColor(.textPrimary)
                        
                        Text("Start week on \(day.rawValue.lowercased())")
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }
                    
                    Spacer()
                    
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(.primary)
                    } else {
                        Image(systemName: "circle")
                            .font(.title3)
                            .foregroundColor(.textTertiary)
                    }
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var dayIcon: String {
        switch day {
        case .monday: return "calendar.circle.fill"
        case .tuesday: return "calendar.circle.fill"
        case .wednesday: return "calendar.circle.fill"
        case .thursday: return "calendar.circle.fill"
        case .friday: return "calendar.circle.fill"
        case .saturday: return "calendar.circle.fill"
        case .sunday: return "calendar.circle.fill"
        }
    }
}

#Preview {
    WeekStartPickerView(selectedWeekStart: .constant(.monday))
        .preferredColorScheme(.dark)
}