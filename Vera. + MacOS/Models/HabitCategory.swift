import Foundation
import SwiftUI

enum HabitCategory: String, CaseIterable, Codable {
    case health = "health"
    case productivity = "productivity"
    case mindfulness = "mindfulness"
    case social = "social"
    case learning = "learning"
    case creative = "creative"
    case fitness = "fitness"
    case personal = "personal"
    
    var displayName: String {
        switch self {
        case .health: return "Health"
        case .productivity: return "Productivity"
        case .mindfulness: return "Mindfulness"
        case .social: return "Social"
        case .learning: return "Learning"
        case .creative: return "Creative"
        case .fitness: return "Fitness"
        case .personal: return "Personal"
        }
    }
    
    var color: Color {
        switch self {
        case .health: return .health
        case .productivity: return .productivity
        case .mindfulness: return .mindfulness
        case .social: return .social
        case .learning: return .learning
        case .creative: return .creative
        case .fitness: return .fitness
        case .personal: return .personal
        }
    }
    
    var defaultIcon: String {
        switch self {
        case .health: return "heart.fill"
        case .productivity: return "clock.fill"
        case .mindfulness: return "leaf.fill"
        case .social: return "person.2.fill"
        case .learning: return "book.fill"
        case .creative: return "paintbrush.fill"
        case .fitness: return "dumbbell.fill"
        case .personal: return "person.fill"
        }
    }
}

enum DayOfWeek: String, CaseIterable, Codable {
    case monday = "Monday"
    case tuesday = "Tuesday"
    case wednesday = "Wednesday"
    case thursday = "Thursday"
    case friday = "Friday"
    case saturday = "Saturday"
    case sunday = "Sunday"
    
    var shortName: String {
        String(rawValue.prefix(3))
    }
    
    var weekdayIndex: Int {
        switch self {
        case .sunday: return 1
        case .monday: return 2
        case .tuesday: return 3
        case .wednesday: return 4
        case .thursday: return 5
        case .friday: return 6
        case .saturday: return 7
        }
    }
}