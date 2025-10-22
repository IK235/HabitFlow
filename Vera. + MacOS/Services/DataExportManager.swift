import Foundation
import SwiftUI

@MainActor
class DataExportManager: ObservableObject {
    static let shared = DataExportManager()
    
    @Published var isExporting = false
    @Published var exportState: ExportState = .idle
    
    enum ExportState: Equatable {
        case idle
        case exporting
        case success(URL)
        case failed(String)
        
        static func == (lhs: ExportState, rhs: ExportState) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle), (.exporting, .exporting):
                return true
            case (.success(let url1), .success(let url2)):
                return url1 == url2
            case (.failed(let error1), .failed(let error2)):
                return error1 == error2
            default:
                return false
            }
        }
    }
    
    enum ExportFormat: String, CaseIterable {
        case csv = "CSV"
        case json = "JSON"
        case pdf = "PDF"
        
        var displayName: String {
            switch self {
            case .csv: return "CSV Format"
            case .json: return "JSON Format"
            case .pdf: return "PDF Report"
            }
        }
        
        var description: String {
            switch self {
            case .csv: return "Perfect for spreadsheet analysis"
            case .json: return "Raw data for developers"
            case .pdf: return "Beautiful habit summary"
            }
        }
        
        var icon: String {
            switch self {
            case .csv: return "tablecells.fill"
            case .json: return "doc.text.fill"
            case .pdf: return "doc.richtext.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .csv: return .green
            case .json: return .blue
            case .pdf: return .red
            }
        }
        
        var fileExtension: String {
            return rawValue.lowercased()
        }
        
        var mimeType: String {
            switch self {
            case .csv: return "text/csv"
            case .json: return "application/json"
            case .pdf: return "application/pdf"
            }
        }
    }
    
    private init() {}
    
    func exportToCSV() async -> URL? {
        let habitManager = HabitManager.shared
        return await export(
            format: .csv,
            habits: habitManager.habits,
            includeStatistics: true,
            includeCompletions: true,
            includeStreaks: true,
            dateRange: nil
        )
    }
    
    func exportToJSON() async -> URL? {
        let habitManager = HabitManager.shared
        return await export(
            format: .json,
            habits: habitManager.habits,
            includeStatistics: true,
            includeCompletions: true,
            includeStreaks: true,
            dateRange: nil
        )
    }
    
    func exportToPDF() async -> URL? {
        let habitManager = HabitManager.shared
        return await export(
            format: .pdf,
            habits: habitManager.habits,
            includeStatistics: true,
            includeCompletions: true,
            includeStreaks: true,
            dateRange: nil
        )
    }
    
    func exportData(
        format: ExportFormat,
        habits: [Habit],
        includeStatistics: Bool = true,
        includeCompletions: Bool = true,
        includeStreaks: Bool = true,
        dateRange: DateInterval? = nil
    ) async {
        isExporting = true
        exportState = .exporting
        
        do {
            let url = await export(
                format: format,
                habits: habits,
                includeStatistics: includeStatistics,
                includeCompletions: includeCompletions,
                includeStreaks: includeStreaks,
                dateRange: dateRange
            )
            
            if let url = url {
                exportState = .success(url)
            } else {
                exportState = .failed("Export failed")
            }
        } catch {
            exportState = .failed(error.localizedDescription)
        }
        
        isExporting = false
    }
    
    private func export(
        format: ExportFormat,
        habits: [Habit],
        includeStatistics: Bool,
        includeCompletions: Bool,
        includeStreaks: Bool,
        dateRange: DateInterval?
    ) async -> URL? {
        do {
            let url = try await generateExportFile(
                format: format,
                habits: habits,
                includeStatistics: includeStatistics,
                includeCompletions: includeCompletions,
                includeStreaks: includeStreaks,
                dateRange: dateRange
            )
            return url
        } catch {
            return nil
        }
    }
    
    private func generateExportFile(
        format: ExportFormat,
        habits: [Habit],
        includeStatistics: Bool,
        includeCompletions: Bool,
        includeStreaks: Bool,
        dateRange: DateInterval?
    ) async throws -> URL {
        
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileName = "vana_habits_export_\(dateString()).\(format.fileExtension)"
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        let content: String
        switch format {
        case .csv:
            content = generateCSVContent(habits: habits)
        case .json:
            content = generateJSONContent(habits: habits)
        case .pdf:
            content = generatePDFContent(habits: habits)
        }
        
        try content.write(to: fileURL, atomically: true, encoding: .utf8)
        return fileURL
    }
    
    private func generateCSVContent(habits: [Habit]) -> String {
        var csv = "Habit Name,Category,Created Date,Current Streak,Total Completions,Last Completed\n"
        
        for habit in habits {
            let name = habit.name.csvEscaped
            let category = habit.category.rawValue.csvEscaped
            let createdDate = formatDate(habit.createdAt)
            let currentStreak = "\(habit.currentStreak)"
            let totalCompletions = "\(habit.totalCompletions)"
            let lastCompleted = habit.lastCompletedDate.map(formatDate) ?? "Never"
            
            csv += "\(name),\(category),\(createdDate),\(currentStreak),\(totalCompletions),\(lastCompleted)\n"
        }
        
        return csv
    }
    
    private func generateJSONContent(habits: [Habit]) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        encoder.dateEncodingStrategy = .iso8601
        
        let exportData = ExportData(
            exportDate: Date(),
            appVersion: "1.0.0",
            totalHabits: habits.count,
            habits: habits.map { habit in
                HabitExportData(
                    id: habit.id.uuidString,
                    name: habit.name,
                    category: habit.category.rawValue,
                    createdAt: habit.createdAt,
                    currentStreak: habit.currentStreak,
                    totalCompletions: habit.totalCompletions,
                    completions: habit.completions.map { completion in
                        CompletionExportData(
                            date: completion.date,
                            notes: nil  // Notes feature not yet implemented
                        )
                    }
                )
            }
        )
        
        guard let jsonData = try? encoder.encode(exportData),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            return "{\"error\": \"Failed to encode data\"}"
        }
        
        return jsonString
    }
    
    private func generatePDFContent(habits: [Habit]) -> String {
        // For now, return formatted text. In a real app, this would generate actual PDF
        var content = "RYTM HABITS REPORT\n"
        content += "Generated on: \(formatDate(Date()))\n\n"
        content += "SUMMARY\n"
        content += "Total Habits: \(habits.count)\n"
        content += "Active Streaks: \(habits.filter { $0.currentStreak > 0 }.count)\n\n"
        
        content += "HABIT DETAILS\n"
        for habit in habits {
            content += "\n\(habit.name)\n"
            content += "Category: \(habit.category.rawValue.capitalized)\n"
            content += "Current Streak: \(habit.currentStreak) days\n"
            content += "Total Completions: \(habit.totalCompletions)\n"
            content += "Created: \(formatDate(habit.createdAt))\n"
        }
        
        return content
    }
    
    private func dateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        return formatter.string(from: Date())
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

// MARK: - Export Data Models

struct ExportData: Codable {
    let exportDate: Date
    let appVersion: String
    let totalHabits: Int
    let habits: [HabitExportData]
}

struct HabitExportData: Codable {
    let id: String
    let name: String
    let category: String
    let createdAt: Date
    let currentStreak: Int
    let totalCompletions: Int
    let completions: [CompletionExportData]
}

struct CompletionExportData: Codable {
    let date: Date
    let notes: String?
}


// MARK: - String CSV Extension
extension String {
    var csvEscaped: String {
        if self.contains(",") || self.contains("\"") || self.contains("\n") {
            return "\"" + self.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return self
    }
}