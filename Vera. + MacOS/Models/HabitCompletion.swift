import Foundation
import SwiftData

@Model
class HabitCompletion {
    var id: UUID = UUID()
    var habitId: UUID
    var date: Date
    var completionTime: TimeInterval // Time taken to complete (if applicable)
    var note: String?
    
    init(habitId: UUID, date: Date = Date()) {
        self.habitId = habitId
        self.date = date
        self.completionTime = 0
    }
}