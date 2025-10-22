import SwiftUI

struct DataExportView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var exportManager = DataExportManager.shared
    @StateObject private var habitManager = HabitManager.shared
    @State private var selectedFormat: DataExportManager.ExportFormat = .csv
    @State private var selectedDateRange: DateRange = .all
    @State private var includeStatistics = true
    @State private var includeCompletions = true
    @State private var includeStreaks = true
    @State private var showingShareSheet = false
    @State private var exportURL: URL?

    enum DateRange: String, CaseIterable {
        case lastWeek = "Last 7 days"
        case lastMonth = "Last 30 days"
        case last3Months = "Last 3 months"
        case lastYear = "Last year"
        case all = "All time"
    }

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

                        Text("Export Data")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)

                        Text("Download your habit data for backup or analysis")
                            .font(.subheadline)
                            .foregroundColor(.textSecondary)
                            .multilineTextAlignment(.center)
                    }

                    // Premium Banner
                    NotionCard(showShadow: true) {
                        HStack {
                            VStack(alignment: .leading, spacing: LayoutConstants.spacingXS) {
                                HStack {
                                    Image(systemName: "crown.fill")
                                        .font(.title3)
                                        .foregroundColor(.accent)

                                    Text("Vera Pro Feature")
                                        .font(.headline)
                                        .fontWeight(.bold)
                                        .foregroundColor(.accent)
                                }

                                Text("Export your data in multiple formats")
                                    .font(.subheadline)
                                    .foregroundColor(.textSecondary)
                            }

                            Spacer()

                            Image(systemName: "square.and.arrow.up.fill")
                                .font(.largeTitle)
                                .foregroundColor(.accent)
                        }
                    }

                    // Export Format
                    VStack(spacing: LayoutConstants.spacingM) {
                        NotionSectionHeader("Export Format", subtitle: "Choose how to export your data")

                        VStack(spacing: LayoutConstants.spacingS) {
                            ForEach(DataExportManager.ExportFormat.allCases, id: \.self) { format in
                                ExportFormatCard(
                                    format: format,
                                    isSelected: selectedFormat == format
                                ) {
                                    selectedFormat = format
                                    HapticManager.shared.lightTap()
                                }
                            }
                        }
                    }

                    // Date Range
                    VStack(spacing: LayoutConstants.spacingM) {
                        NotionSectionHeader("Date Range", subtitle: "Select time period")

                        VStack(spacing: LayoutConstants.spacingS) {
                            ForEach(DateRange.allCases, id: \.self) { range in
                                DateRangeCard(
                                    range: range,
                                    isSelected: selectedDateRange == range
                                ) {
                                    selectedDateRange = range
                                    HapticManager.shared.lightTap()
                                }
                            }
                        }
                    }

                    // Data Options
                    VStack(spacing: LayoutConstants.spacingM) {
                        NotionSectionHeader("Include Data", subtitle: "What to export")

                        VStack(spacing: LayoutConstants.spacingS) {
                            ExportToggleRow(
                                icon: "chart.bar.fill",
                                title: "Statistics",
                                subtitle: "Completion rates and analytics",
                                isEnabled: $includeStatistics,
                                color: .secondary
                            )

                            ExportToggleRow(
                                icon: "checkmark.circle.fill",
                                title: "Completions",
                                subtitle: "Daily completion records",
                                isEnabled: $includeCompletions,
                                color: .secondary
                            )

                            ExportToggleRow(
                                icon: "flame.fill",
                                title: "Streaks",
                                subtitle: "Streak history and milestones",
                                isEnabled: $includeStreaks,
                                color: .accent
                            )
                        }
                    }

                    // Export Preview
                    VStack(spacing: LayoutConstants.spacingM) {
                        NotionSectionHeader("Export Preview", subtitle: "What you'll get")

                        NotionCard {
                            VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                                ExportPreviewRow(
                                    icon: "person.3.fill",
                                    title: "\(habitManager.habits.count) Habits",
                                    subtitle: "All your tracked habits"
                                )

                                ExportPreviewRow(
                                    icon: "calendar.circle.fill",
                                    title: "\(totalCompletions) Completions",
                                    subtitle: "Historical completion data"
                                )

                                ExportPreviewRow(
                                    icon: "flame.fill",
                                    title: "\(activeStreaks) Active Streaks",
                                    subtitle: "Current habit streaks"
                                )

                                ExportPreviewRow(
                                    icon: "chart.line.uptrend.xyaxis",
                                    title: "Analytics Data",
                                    subtitle: "Performance insights"
                                )
                            }
                        }
                    }

                    // Export Button
                    VStack(spacing: LayoutConstants.spacingM) {
                        Button(action: exportData) {
                            HStack {
                                if exportManager.isExporting {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                        .tint(.white)
                                } else {
                                    Image(systemName: "square.and.arrow.up")
                                        .font(.headline)
                                }

                                Text(exportManager.isExporting ? "Exporting..." : "Export Data")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.primary)
                            .cornerRadius(LayoutConstants.cornerRadiusMedium)
                        }
                        .disabled(exportManager.isExporting)
                    }

                    Spacer()
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)
                .padding(.vertical, LayoutConstants.spacingL)
            }
            .background(Color.backgroundPrimary)
            
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.primary)
                }
            }
            .onChange(of: exportManager.exportState) { _, state in
                switch state {
                case .success(let url):
                    exportURL = url
                    showingShareSheet = true
                case .failed(let error):
                    print("Export failed: \(error)")
                default:
                    break
                }
            }
        }
    }

    private var totalCompletions: Int {
        habitManager.habits.reduce(0) { $0 + $1.totalCompletions }
    }

    private var activeStreaks: Int {
        habitManager.habits.filter { $0.currentStreak > 0 }.count
    }

    private func exportData() {
        Task {
            await exportManager.exportData(
                format: selectedFormat,
                habits: habitManager.habits,
                includeStatistics: includeStatistics,
                includeCompletions: includeCompletions,
                includeStreaks: includeStreaks,
                dateRange: dateRangeToDateInterval(selectedDateRange)
            )
        }
    }

    private func dateRangeToDateInterval(_ range: DateRange) -> DateInterval? {
        let calendar = Calendar.current
        let now = Date()

        switch range {
        case .lastWeek:
            return DateInterval(start: calendar.date(byAdding: .day, value: -7, to: now)!, end: now)
        case .lastMonth:
            return DateInterval(start: calendar.date(byAdding: .day, value: -30, to: now)!, end: now)
        case .last3Months:
            return DateInterval(start: calendar.date(byAdding: .month, value: -3, to: now)!, end: now)
        case .lastYear:
            return DateInterval(start: calendar.date(byAdding: .year, value: -1, to: now)!, end: now)
        case .all:
            return nil
        }
    }
}

struct ExportFormatCard: View {
    let format: DataExportManager.ExportFormat
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            NotionCard {
                HStack {
                    Image(systemName: formatIcon)
                        .font(.title3)
                        .foregroundColor(isSelected ? .primary : .textSecondary)
                        .frame(width: 24)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(format.displayName)
                            .font(.headline)
                            .fontWeight(.medium)
                            .foregroundColor(.textPrimary)

                        Text(format.description)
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

    private var formatIcon: String {
        switch format {
        case .csv: return "tablecells.fill"
        case .json: return "curlybraces"
        case .pdf: return "doc.text.fill"
        }
    }
}

struct DateRangeCard: View {
    let range: DataExportView.DateRange
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            NotionCard {
                HStack {
                    Image(systemName: "calendar.circle.fill")
                        .font(.title3)
                        .foregroundColor(isSelected ? .primary : .textSecondary)
                        .frame(width: 24)

                    Text(range.rawValue)
                        .font(.headline)
                        .fontWeight(.medium)
                        .foregroundColor(.textPrimary)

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
}

struct ExportToggleRow: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var isEnabled: Bool
    let color: Color

    var body: some View {
        NotionCard {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.medium)
                        .foregroundColor(.textPrimary)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }

                Spacer()

                Toggle("", isOn: $isEnabled)
                    .tint(color)
            }
        }
    }
}

struct ExportPreviewRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(width: 16)

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.textPrimary)

                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(.textSecondary)
            }

            Spacer()
        }
    }
}