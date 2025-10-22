import Foundation
import SwiftUI

// MARK: - Firebase Configuration
struct FirebaseConfig {
    static let isDemoMode = true // Set to false when you have real Firebase project
    
    static func configure() {
        if isDemoMode {
            print("🔥 Firebase Demo Mode - Using local simulation")
            // In demo mode, we'll simulate Firebase without actually initializing it
        } else {
            // FirebaseApp.configure() - Requires Firebase SDK
            print("🔥 Firebase configured with real project")
        }
    }
}

// MARK: - Mock Firebase Types (for demo mode)
struct MockFirebaseAuth {
    static func auth() -> MockAuth {
        return MockAuth()
    }
}

struct MockAuth {
    var currentUser: MockUser? = nil
    
    func createUser(withEmail email: String, password: String) async throws -> MockAuthDataResult {
        return MockAuthDataResult(user: MockUser(uid: "demo-\(email.hash)", email: email))
    }
    
    func signIn(withEmail email: String, password: String) async throws -> MockAuthDataResult {
        return MockAuthDataResult(user: MockUser(uid: "demo-\(email.hash)", email: email))
    }
    
    func signOut() throws {
        // Mock sign out
    }
    
    func addStateDidChangeListener(_ listener: @escaping (MockAuth?, MockUser?) -> Void) {
        // Mock listener
    }
}

struct MockAuthDataResult {
    let user: MockUser
}

struct MockUser {
    let uid: String
    let email: String?
    var displayName: String?
    var photoURL: URL?
    var isEmailVerified: Bool = true
    let metadata: MockUserMetadata = MockUserMetadata()
    
    func createProfileChangeRequest() -> MockUserProfileChangeRequest {
        return MockUserProfileChangeRequest()
    }
}

struct MockUserProfileChangeRequest {
    var displayName: String?
    
    func commitChanges() async throws {
        // Mock commit
    }
}

struct MockUserMetadata {
    let creationDate: Date? = Date()
}

struct MockFirestore {
    static func firestore() -> MockFirestore {
        return MockFirestore()
    }
    
    func collection(_ path: String) -> MockCollectionReference {
        return MockCollectionReference(path: path)
    }
}

struct MockCollectionReference {
    let path: String
    
    func document(_ documentPath: String) -> MockDocumentReference {
        return MockDocumentReference(path: "\(path)/\(documentPath)")
    }
    
    func whereField(_ field: String, isEqualTo value: Any) -> MockQuery {
        return MockQuery()
    }
    
    func addDocument(data: [String: Any]) async throws {
        // Mock add document
    }
}

struct MockDocumentReference {
    let path: String
    
    func setData(_ documentData: [String: Any]) async throws {
        // Mock set data
    }
}

struct MockQuery {
    func whereField(_ field: String, isEqualTo value: Any) -> MockQuery {
        return self
    }
    
    func order(by field: String, descending: Bool = false) -> MockQuery {
        return self
    }
    
    func getDocuments() async throws -> MockQuerySnapshot {
        return MockQuerySnapshot(documents: [])
    }
}

struct MockQuerySnapshot {
    let documents: [MockDocumentSnapshot]
}

struct MockDocumentSnapshot {
    func data() -> [String: Any] {
        return [:]
    }
}

struct MockTimestamp {
    init(date: Date) {}
}

// MARK: - Firebase Manager
@MainActor
class FirebaseManager: ObservableObject {
    static let shared = FirebaseManager()
    
    @Published var currentUser: User?
    @Published var isAuthenticated = false
    @Published var authState: AuthState = .loading
    
    enum AuthState {
        case loading
        case authenticated
        case unauthenticated  
        case error(String)
    }
    
    private init() {
        FirebaseConfig.configure()
        
        Task {
            await checkAuthStatus()
            if !FirebaseConfig.isDemoMode {
                setupAuthStateListener()
            }
        }
    }
    
    // MARK: - Authentication Methods
    
    func checkAuthStatus() async {
        if FirebaseConfig.isDemoMode {
            await checkDemoAuthStatus()
        } else {
            await checkFirebaseAuthStatus()
        }
    }
    
    private func checkDemoAuthStatus() async {
        // For fresh start - clear any previous demo authentication
        // This ensures users see the auth screen
        UserDefaults.standard.set(false, forKey: "demo_authenticated")
        
        authState = .unauthenticated
        isAuthenticated = false
        currentUser = nil
        print("🔥 Fresh demo start - auth screen will show")
    }
    
    private func checkFirebaseAuthStatus() async {
        if let firebaseUser = MockFirebaseAuth.auth().currentUser {
            await handleFirebaseUser(firebaseUser)
        } else {
            authState = .unauthenticated
            isAuthenticated = false
            currentUser = nil
        }
    }
    
    func signUpWithEmail(_ email: String, password: String, name: String) async -> Result<Void, Error> {
        authState = .loading
        
        if FirebaseConfig.isDemoMode {
            return await demoSignUp(email: email, password: password, name: name)
        } else {
            return await firebaseSignUp(email: email, password: password, name: name)
        }
    }
    
    private func demoSignUp(email: String, password: String, name: String) async -> Result<Void, Error> {
        // Simulate network delay
        try? await Task.sleep(nanoseconds: 1_500_000_000)
        
        // Simple demo validation
        guard password.count >= 6 else {
            authState = .error("Password too short")
            return .failure(NSError(domain: "DemoAuth", code: -1, userInfo: [NSLocalizedDescriptionKey: "Password must be at least 6 characters"]))
        }
        
        // Check if user already exists
        if UserDefaults.standard.string(forKey: "demo_user_email") == email {
            authState = .error("Account already exists")
            return .failure(NSError(domain: "DemoAuth", code: -1, userInfo: [NSLocalizedDescriptionKey: "Account already exists with this email"]))
        }
        
        // Store demo credentials
        UserDefaults.standard.set(true, forKey: "demo_authenticated")
        UserDefaults.standard.set(email, forKey: "demo_user_email")
        UserDefaults.standard.set(name, forKey: "demo_user_name")
        UserDefaults.standard.set(password, forKey: "demo_user_password")
        
        // Create demo user
        let user = User(
            id: "demo-user-\(email.hash)",
            email: email,
            name: name,
            profileImageURL: nil,
            isEmailVerified: true,
            createdAt: Date(),
            lastLoginAt: Date()
        )
        
        currentUser = user
        isAuthenticated = true
        authState = .authenticated
        
        print("✅ Demo user created: \(email)")
        return .success(())
    }
    
    private func firebaseSignUp(email: String, password: String, name: String) async -> Result<Void, Error> {
        do {
            let result = try await MockFirebaseAuth.auth().createUser(withEmail: email, password: password)
            
            // Update display name
            var changeRequest = result.user.createProfileChangeRequest()
            changeRequest.displayName = name
            try await changeRequest.commitChanges()
            
            await handleFirebaseUser(result.user)
            print("✅ Firebase user created: \(email)")
            return .success(())
        } catch {
            authState = .error(error.localizedDescription)
            print("❌ Firebase signup error: \(error)")
            return .failure(error)
        }
    }
    
    func signInWithEmail(_ email: String, password: String) async -> Result<Void, Error> {
        authState = .loading
        
        if FirebaseConfig.isDemoMode {
            return await demoSignIn(email: email, password: password)
        } else {
            return await firebaseSignIn(email: email, password: password)
        }
    }
    
    private func demoSignIn(email: String, password: String) async -> Result<Void, Error> {
        // Simulate network delay
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Check stored demo credentials
        let storedEmail = UserDefaults.standard.string(forKey: "demo_user_email")
        let storedPassword = UserDefaults.standard.string(forKey: "demo_user_password")
        let storedName = UserDefaults.standard.string(forKey: "demo_user_name")
        
        guard storedEmail == email && storedPassword == password,
              let name = storedName else {
            authState = .error("Invalid credentials")
            return .failure(NSError(domain: "DemoAuth", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid email or password"]))
        }
        
        // Authenticate user
        UserDefaults.standard.set(true, forKey: "demo_authenticated")
        
        let user = User(
            id: "demo-user-\(email.hash)",
            email: email,
            name: name,
            profileImageURL: nil,
            isEmailVerified: true,
            createdAt: Date(),
            lastLoginAt: Date()
        )
        
        currentUser = user
        isAuthenticated = true
        authState = .authenticated
        
        print("✅ Demo user signed in: \(email)")
        return .success(())
    }
    
    private func firebaseSignIn(email: String, password: String) async -> Result<Void, Error> {
        do {
            let result = try await MockFirebaseAuth.auth().signIn(withEmail: email, password: password)
            await handleFirebaseUser(result.user)
            print("✅ Firebase user signed in: \(email)")
            return .success(())
        } catch {
            authState = .error("Invalid email or password")
            print("❌ Firebase signin error: \(error)")
            return .failure(error)
        }
    }
    
    func signOut() async {
        if FirebaseConfig.isDemoMode {
            await demoSignOut()
        } else {
            await firebaseSignOut()
        }
    }
    
    private func demoSignOut() async {
        UserDefaults.standard.set(false, forKey: "demo_authenticated")
        
        currentUser = nil
        isAuthenticated = false
        authState = .unauthenticated
        
        print("✅ Demo user signed out")
    }
    
    private func firebaseSignOut() async {
        do {
            try MockFirebaseAuth.auth().signOut()
            
            currentUser = nil
            isAuthenticated = false
            authState = .unauthenticated
            
            print("✅ Firebase user signed out")
        } catch {
            print("❌ Firebase signout error: \(error)")
        }
    }
    
    // MARK: - Habit CRUD Operations
    
    func createHabit(_ habit: Habit) async -> Result<Void, Error> {
        guard let user = currentUser else {
            return .failure(NSError(domain: "Auth", code: -1, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"]))
        }
        
        if FirebaseConfig.isDemoMode {
            // Demo mode - just simulate success
            print("🔥 Demo: Would create habit '\(habit.name)' for user \(user.email)")
            return .success(())
        }
        
        // Real Firebase implementation
        do {
            let habitData: [String: Any] = [
                "id": habit.id.uuidString,
                "user_id": user.id,
                "name": habit.name,
                "category": habit.category.rawValue,
                "scheduled_days": habit.scheduledDays.map { $0.rawValue },
                "target_count": habit.targetCount as Any,
                "is_active": habit.isActive,
                "color": habit.color,
                "icon_name": habit.iconName,
                "created_at": MockTimestamp(date: habit.createdAt)
            ]
            
            try await MockFirestore.firestore()
                .collection("habits")
                .document(habit.id.uuidString)
                .setData(habitData)
            
            print("✅ Firebase habit created: \(habit.name)")
            return .success(())
        } catch {
            print("❌ Firebase create habit error: \(error)")
            return .failure(error)
        }
    }
    
    func fetchHabits() async -> Result<[Habit], Error> {
        guard let user = currentUser else {
            return .failure(NSError(domain: "Auth", code: -1, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"]))
        }
        
        if FirebaseConfig.isDemoMode {
            // Demo mode - return empty array (habits will be managed locally)
            print("🔥 Demo: Would fetch habits for user \(user.email)")
            return .success([])
        }
        
        // Real Firebase implementation
        do {
            let snapshot = try await MockFirestore.firestore()
                .collection("habits")
                .whereField("user_id", isEqualTo: user.id)
                .whereField("is_active", isEqualTo: true)
                .order(by: "created_at", descending: true)
                .getDocuments()
            
            let habits = snapshot.documents.compactMap { doc -> Habit? in
                let data = doc.data()
                // Convert Firebase document to Habit object
                // Implementation would go here
                return nil // Placeholder
            }
            
            print("✅ Firebase habits fetched: \(habits.count)")
            return .success(habits)
        } catch {
            print("❌ Firebase fetch habits error: \(error)")
            return .failure(error)
        }
    }
    
    func recordCompletion(habitId: UUID, date: Date = Date()) async -> Result<Void, Error> {
        guard let user = currentUser else {
            return .failure(NSError(domain: "Auth", code: -1, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"]))
        }
        
        if FirebaseConfig.isDemoMode {
            print("🔥 Demo: Would record completion for habit \(habitId)")
            return .success(())
        }
        
        // Real Firebase implementation
        do {
            let completionData: [String: Any] = [
                "id": UUID().uuidString,
                "habit_id": habitId.uuidString,
                "user_id": user.id,
                "completed_at": MockTimestamp(date: date)
            ]
            
            try await MockFirestore.firestore()
                .collection("habit_completions")
                .addDocument(data: completionData)
            
            print("✅ Firebase completion recorded for habit: \(habitId)")
            return .success(())
        } catch {
            print("❌ Firebase record completion error: \(error)")
            return .failure(error)
        }
    }
    
    // MARK: - Private Methods
    
    private func handleFirebaseUser(_ firebaseUser: MockUser) async {
        let user = User(
            id: firebaseUser.uid,
            email: firebaseUser.email ?? "",
            name: firebaseUser.displayName ?? extractNameFromEmail(firebaseUser.email ?? ""),
            profileImageURL: firebaseUser.photoURL?.absoluteString,
            isEmailVerified: firebaseUser.isEmailVerified,
            createdAt: firebaseUser.metadata.creationDate ?? Date(),
            lastLoginAt: Date()
        )
        
        currentUser = user
        isAuthenticated = true
        authState = .authenticated
    }
    
    private func setupAuthStateListener() {
        MockFirebaseAuth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                if let user = user {
                    await self?.handleFirebaseUser(user)
                } else {
                    self?.currentUser = nil
                    self?.isAuthenticated = false
                    self?.authState = .unauthenticated
                }
            }
        }
    }
    
    private func extractNameFromEmail(_ email: String) -> String {
        let components = email.components(separatedBy: "@")
        return components.first?.capitalized ?? "User"
    }
}

// MARK: - Backwards Compatibility (for existing code)
typealias SupabaseManager = FirebaseManager