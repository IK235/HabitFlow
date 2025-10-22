import Foundation
import SwiftUI
import AuthenticationServices
import CryptoKit

// MARK: - Authentication Manager
@MainActor
class AuthenticationManager: ObservableObject {
    static let shared = AuthenticationManager()
    
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var authState: AuthState = .loading
    @Published var errorMessage: String?
    
    private let userDefaults = UserDefaults.standard
    private let keychain = KeychainManager.shared
    
    enum AuthState {
        case loading
        case authenticated
        case unauthenticated
        case error(String)
    }
    
    init() {
        Task {
            // Use Supabase for real authentication
            await checkAuthenticationStatus()
        }
    }
    
    // MARK: - Public Methods
    
    func checkAuthenticationStatus() async {
        await MainActor.run {
            authState = .loading
        }
        
        // Use Firebase for authentication - no auto-login from stored credentials
        let firebaseManager = FirebaseManager.shared
        await firebaseManager.checkAuthStatus()
        
        // Sync state with Firebase
        await MainActor.run {
            currentUser = firebaseManager.currentUser
            isAuthenticated = firebaseManager.isAuthenticated
            
            switch firebaseManager.authState {
            case .authenticated:
                authState = .authenticated
            case .unauthenticated:
                authState = .unauthenticated
            case .loading:
                authState = .loading
            case .error(let message):
                authState = .error(message)
            }
        }
    }
    
    func signInWithApple(_ result: Result<ASAuthorization, Error>) async {
        switch result {
        case .success(let authorization):
            await handleAppleSignIn(authorization)
        case .failure(let error):
            authState = .error(error.localizedDescription)
            errorMessage = "Apple Sign In failed: \(error.localizedDescription)"
        }
    }
    
    func signInWithEmail(_ email: String, password: String) async {
        await MainActor.run { 
            authState = .loading 
            errorMessage = nil
        }
        
        // Input validation
        guard isValidEmail(email) else {
            await MainActor.run {
                authState = .error("Invalid email format")
                errorMessage = "Please enter a valid email address"
            }
            return
        }
        
        guard password.count >= 6 else {
            await MainActor.run {
                authState = .error("Password too short")
                errorMessage = "Password must be at least 6 characters"
            }
            return
        }
        
        // Use Firebase for authentication
        let result = await FirebaseManager.shared.signInWithEmail(email, password: password)
        
        switch result {
        case .success:
            // Sync state with Firebase
            await syncWithFirebase()
            HapticManager.shared.success()
        case .failure(let error):
            await MainActor.run {
                authState = .error("Sign in failed")
                errorMessage = error.localizedDescription
            }
            HapticManager.shared.error()
        }
    }
    
    func signUpWithEmail(_ email: String, password: String, name: String) async {
        await MainActor.run { 
            authState = .loading 
            errorMessage = nil
        }
        
        // Input validation
        guard isValidEmail(email) else {
            await MainActor.run {
                authState = .error("Invalid email format")
                errorMessage = "Please enter a valid email address"
            }
            return
        }
        
        guard password.count >= 8 else {
            await MainActor.run {
                authState = .error("Password too short")
                errorMessage = "Password must be at least 8 characters"
            }
            return
        }
        
        guard isStrongPassword(password) else {
            await MainActor.run {
                authState = .error("Weak password")
                errorMessage = "Password must contain uppercase, lowercase, number, and special character"
            }
            return
        }
        
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            await MainActor.run {
                authState = .error("Name required")
                errorMessage = "Please enter your full name"
            }
            return
        }
        
        // Use Firebase for registration
        let result = await FirebaseManager.shared.signUpWithEmail(email, password: password, name: name)
        
        switch result {
        case .success:
            await syncWithFirebase()
            HapticManager.shared.success()
        case .failure(let error):
            await MainActor.run {
                authState = .error("Registration failed")
                errorMessage = error.localizedDescription
            }
            HapticManager.shared.error()
        }
    }
    
    func signOut() {
        Task {
            await FirebaseManager.shared.signOut()
            await syncWithFirebase()
            
            // Clear user's habits
            await MainActor.run {
                HabitManager.shared.reloadForUser()
                HapticManager.shared.lightTap()
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func syncWithFirebase() async {
        let firebaseManager = FirebaseManager.shared
        
        await MainActor.run {
            currentUser = firebaseManager.currentUser
            isAuthenticated = firebaseManager.isAuthenticated
            
            switch firebaseManager.authState {
            case .authenticated:
                authState = .authenticated
            case .unauthenticated:
                authState = .unauthenticated
            case .loading:
                authState = .loading
            case .error(let message):
                authState = .error(message)
            }
        }
    }
    
    func deleteAccount() async {
        authState = .loading
        
        // Simulate API call
        try? await Task.sleep(nanoseconds: 1_500_000_000) // 1.5 seconds
        
        // Clear all data
        signOut()
        
        // Clear habit data
        HabitManager.shared.deleteAllData()
        
        HapticManager.shared.warning()
    }
    
    // MARK: - Private Methods
    
    private func handleAppleSignIn(_ authorization: ASAuthorization) async {
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            authState = .error("Invalid Apple ID credential")
            return
        }
        
        let userID = appleIDCredential.user
        let email = appleIDCredential.email ?? "apple_user@icloud.com"
        let name = extractNameFromAppleCredential(appleIDCredential)
        
        let user = User(
            id: userID,
            email: email,
            name: name,
            profileImageURL: nil,
            isEmailVerified: true,
            createdAt: Date(),
            lastLoginAt: Date()
        )
        
        let secureToken = generateSecureToken()
        await completeAuthentication(user: user, token: secureToken)
    }
    
    private func completeAuthentication(user: User, token: String) async {
        // Store user data
        userDefaults.set(user.id, forKey: "user_id")
        userDefaults.set(user.email, forKey: "user_email")
        userDefaults.set(user.name, forKey: "user_name")
        userDefaults.set(user.profileImageURL, forKey: "user_profile_image")
        userDefaults.set(user.isEmailVerified, forKey: "user_email_verified")
        userDefaults.set(user.createdAt, forKey: "user_created_at")
        
        // Store token in keychain
        keychain.set(token, for: "auth_token")
        
        // Update state
        currentUser = user
        isAuthenticated = true
        authState = .authenticated
        errorMessage = nil
        
        // Reload user's habits
        await MainActor.run {
            HabitManager.shared.reloadForUser()
        }
        
        HapticManager.shared.success()
    }
    
    private func extractNameFromEmail(_ email: String) -> String {
        let components = email.components(separatedBy: "@")
        return components.first?.capitalized ?? "User"
    }
    
    private func extractNameFromAppleCredential(_ credential: ASAuthorizationAppleIDCredential) -> String {
        if let fullName = credential.fullName {
            let formatter = PersonNameComponentsFormatter()
            return formatter.string(from: fullName)
        }
        return "Apple User"
    }
    
    // MARK: - Real Authentication Security Methods
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func isStrongPassword(_ password: String) -> Bool {
        // Minimum 8 characters, at least one uppercase, one lowercase, one number, one special character
        let minLength = password.count >= 8
        let hasUppercase = password.rangeOfCharacter(from: .uppercaseLetters) != nil
        let hasLowercase = password.rangeOfCharacter(from: .lowercaseLetters) != nil
        let hasNumbers = password.rangeOfCharacter(from: .decimalDigits) != nil
        let hasSpecialChar = password.rangeOfCharacter(from: CharacterSet(charactersIn: "!@#$%^&*()_+-=[]{}|;:,.<>?")) != nil
        
        return minLength && hasUppercase && hasLowercase && hasNumbers && hasSpecialChar
    }
    
    private func generateSecureUserID(email: String) -> String {
        // Generate a secure, consistent user ID based on email
        let data = email.lowercased().data(using: .utf8)!
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined().prefix(24).description
    }
    
    private func generateSecureToken() -> String {
        // Generate a secure authentication token
        let bytes = (0..<32).map { _ in UInt8.random(in: 0...255) }
        let data = Data(bytes)
        return data.base64EncodedString()
    }
    
    private func hashPassword(_ password: String, salt: String) -> String {
        let saltedPassword = password + salt
        let data = saltedPassword.data(using: .utf8)!
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }
    
    private func generateSalt() -> String {
        let bytes = (0..<16).map { _ in UInt8.random(in: 0...255) }
        let data = Data(bytes)
        return data.base64EncodedString()
    }
    
    private func authenticateWithStoredCredentials(email: String, password: String) async -> Bool {
        // Check if user exists and password matches
        let userID = generateSecureUserID(email: email)
        let storedPasswordKey = "stored_password_\(userID)"
        let storedSaltKey = "stored_salt_\(userID)"
        
        guard let storedPassword = keychain.get(storedPasswordKey),
              let storedSalt = keychain.get(storedSaltKey) else {
            return false
        }
        
        let hashedInputPassword = hashPassword(password, salt: storedSalt)
        return hashedInputPassword == storedPassword
    }
    
    private func userExists(email: String) async -> Bool {
        let userID = generateSecureUserID(email: email)
        let storedPasswordKey = "stored_password_\(userID)"
        return keychain.get(storedPasswordKey) != nil
    }
    
    private func storeUserCredentials(email: String, password: String, name: String) async {
        let userID = generateSecureUserID(email: email)
        let salt = generateSalt()
        let hashedPassword = hashPassword(password, salt: salt)
        
        // Store in keychain securely
        keychain.set(hashedPassword, for: "stored_password_\(userID)")
        keychain.set(salt, for: "stored_salt_\(userID)")
        keychain.set(name, for: "stored_name_\(userID)")
        keychain.set(email, for: "stored_email_\(userID)")
        
        print("✅ User credentials stored securely for: \(email)")
    }
    
    // MARK: - Development Helper
    
    func createTestUser() async {
        // Create a test user for development/demo purposes
        let email = "test@rytm.app"
        let password = "TestPass123!"
        let name = "Test User"
        
        print("🧪 Creating test user: \(email) with password: \(password)")
        await storeUserCredentials(email: email, password: password, name: name)
        print("🧪 Test user created. You can now sign in with:")
        print("   Email: \(email)")
        print("   Password: \(password)")
    }
}

// MARK: - User Model
struct User: Codable, Identifiable {
    let id: String
    let email: String
    let name: String
    let profileImageURL: String?
    let isEmailVerified: Bool
    let createdAt: Date
    let lastLoginAt: Date
    
    var initials: String {
        let components = name.components(separatedBy: " ")
        let initials = components.compactMap { $0.first }.prefix(2)
        return String(initials).uppercased()
    }
    
    var displayName: String {
        return name.isEmpty ? email : name
    }
}

// MARK: - Keychain Manager
class KeychainManager {
    static let shared = KeychainManager()
    
    private init() {}
    
    func set(_ value: String, for key: String) {
        let data = value.data(using: .utf8)!
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }
    
    func get(_ key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: kCFBooleanTrue!,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)
        
        if status == noErr {
            if let data = dataTypeRef as? Data {
                return String(data: data, encoding: .utf8)
            }
        }
        
        return nil
    }
    
    func delete(_ key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        
        SecItemDelete(query as CFDictionary)
    }
}