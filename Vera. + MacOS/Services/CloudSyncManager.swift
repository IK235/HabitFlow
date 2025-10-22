import Foundation
import SwiftData
import SwiftUI
import Combine

@MainActor
class CloudSyncManager: ObservableObject {
    static let shared = CloudSyncManager()
    
    @Published var syncStatus: SyncStatus = .disabled
    @Published var lastSyncDate: Date?
    
    enum SyncStatus {
        case disabled
        case idle
        case syncing
        case success
        case failed(String)
        
        var displayText: String {
            switch self {
            case .disabled: return "Local storage only"
            case .idle: return "Ready to sync"
            case .syncing: return "Syncing..."
            case .success: return "Synced successfully"
            case .failed(let error): return "Sync failed: \(error)"
            }
        }
        
        var color: Color {
            switch self {
            case .disabled: return .textTertiary
            case .idle: return .textSecondary
            case .syncing: return .primary
            case .success: return .secondary
            case .failed: return .warning
            }
        }
    }
    
    private init() {
        // CloudKit disabled - using local storage only
        print("📱 CloudSyncManager initialized in local-only mode")
    }
    
    // MARK: - Public Methods
    
    func checkCloudKitAvailability() {
        // CloudKit disabled - do nothing
        print("📱 CloudKit check skipped (local storage only)")
    }
    
    func forceSyncIfNeeded() async {
        // SwiftData handles local persistence automatically
        // No CloudKit sync needed
        print("📱 Sync skipped (local storage only)")
    }
    
    func syncHabits() async {
        // Local storage only - no sync needed
        await MainActor.run {
            syncStatus = .disabled
        }
    }
    
    // MARK: - Status Helpers
    
    var isCloudKitAvailable: Bool {
        return false // CloudKit is disabled
    }
    
    var syncStatusIcon: String {
        switch syncStatus {
        case .disabled: return "internaldrive"
        case .idle: return "icloud"
        case .syncing: return "icloud.and.arrow.up"
        case .success: return "icloud.and.arrow.down"
        case .failed: return "icloud.slash"
        }
    }
}

// MARK: - Extensions for local storage only
extension HabitManager {
    func enableLocalStorage() {
        CloudSyncManager.shared.syncStatus = .disabled
    }
}
