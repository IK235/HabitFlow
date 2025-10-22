import SwiftUI
import AuthenticationServices

struct AuthenticationView: View {
    @StateObject private var authManager = AuthenticationManager.shared
    @State private var showingSignUp = false
    @State private var animateGradient = false
    
    var body: some View {
        ZStack {
            // Animated background
            LinearGradient(
                colors: [
                    Color.backgroundPrimary,
                    Color.primary.opacity(0.1),
                    Color.accent.opacity(0.05),
                    Color.backgroundPrimary
                ],
                startPoint: animateGradient ? .topLeading : .bottomTrailing,
                endPoint: animateGradient ? .bottomTrailing : .topLeading
            )
            .animation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true), value: animateGradient)
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: LayoutConstants.spacingXL) {
                    Spacer(minLength: 60)
                    
                    // Logo and Title
                    logoSection
                    
                    // Toggle between Sign In/Sign Up
                    if showingSignUp {
                        SignUpView()
                    } else {
                        SignInView()
                    }
                    
                    // Divider
                    HStack {
                        Rectangle()
                            .fill(Color.textTertiary.opacity(0.3))
                            .frame(height: 1)
                        
                        Text("or")
                            .font(.caption)
                            .foregroundColor(Color.textTertiary)
                            .padding(.horizontal, LayoutConstants.spacingM)
                        
                        Rectangle()
                            .fill(Color.textTertiary.opacity(0.3))
                            .frame(height: 1)
                    }
                    .padding(.horizontal, LayoutConstants.horizontalMargin)
                    
                    // Apple Sign In
                    appleSignInButton
                    
                    // Toggle Sign In/Sign Up
                    toggleButton
                    
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)
            }
        }
        .onAppear {
            animateGradient = true
        }
        .alert("Authentication Error", isPresented: .constant(authManager.errorMessage != nil)) {
            Button("OK") {
                authManager.errorMessage = nil
            }
        } message: {
            if let error = authManager.errorMessage {
                Text(error)
            }
        }
    }
    
    private var logoSection: some View {
        VStack(spacing: LayoutConstants.spacingL) {
            VeraLogo(size: .large, animated: true)
                .slideIn()
            
            VStack(spacing: LayoutConstants.spacingS) {
                Text("Welcome to")
                    .font(.title2)
                    .foregroundColor(Color.textSecondary)
                    .slideIn(delay: 0.2)
                
                Text("Vera.")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.accent, Color.primary],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .slideIn(delay: 0.4)
                
                Text("Master your daily rhythms")
                    .font(.body)
                    .foregroundColor(Color.textSecondary)
                    .multilineTextAlignment(.center)
                    .slideIn(delay: 0.6)
            }
        }
    }
    
    private var appleSignInButton: some View {
        SignInWithAppleButton { request in
            request.requestedScopes = [.fullName, .email]
        } onCompletion: { result in
            Task {
                await authManager.signInWithApple(result)
            }
        }
        .signInWithAppleButtonStyle(.whiteOutline)
        .frame(height: 56)
        .cornerRadius(LayoutConstants.cornerRadiusLarge)
        .padding(.horizontal, LayoutConstants.horizontalMargin)
        .slideIn(delay: 0.8)
    }
    
    private var toggleButton: some View {
        Button(action: {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                showingSignUp.toggle()
            }
        }) {
            HStack(spacing: LayoutConstants.spacingXS) {
                Text(showingSignUp ? "Already have an account?" : "Don't have an account?")
                    .font(.body)
                    .foregroundColor(Color.textSecondary)
                
                Text(showingSignUp ? "Sign In" : "Sign Up")
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.accent)
            }
        }
        .slideIn(delay: 1.0)
    }
}

struct SignInView: View {
    @StateObject private var authManager = AuthenticationManager.shared
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    
    var body: some View {
        VStack(spacing: LayoutConstants.spacingL) {
            VStack(spacing: LayoutConstants.spacingM) {
                Text("Sign In")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(Color.textPrimary)
                
                Text("Welcome back! Enter your credentials to continue")
                    .font(.body)
                    .foregroundColor(Color.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            VStack(spacing: LayoutConstants.spacingM) {
                // Email Field
                VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                    Text("Email")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textPrimary)
                    
                    TextField("Enter your email", text: $email)
                        .textFieldStyle(VeraTextFieldStyle())
                }
                
                // Password Field
                VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                    Text("Password")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textPrimary)
                    
                    SecureField("Enter your password", text: $password)
                        .textFieldStyle(VeraTextFieldStyle())
                }
            }
            
            // Sign In Button
            Button(action: {
                Task {
                    isLoading = true
                    await authManager.signInWithEmail(email, password: password)
                    isLoading = false
                }
            }) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .scaleEffect(0.8)
                            .tint(.black)
                    } else {
                        Text("Sign In")
                            .fontWeight(.semibold)
                    }
                }
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    LinearGradient(
                        colors: [Color.accent, Color.accent.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(LayoutConstants.cornerRadiusLarge)
                .shadow(color: Color.accent.opacity(0.3), radius: 10, x: 0, y: 4)
            }
            .disabled(email.isEmpty || password.isEmpty || isLoading)
            .opacity(email.isEmpty || password.isEmpty || isLoading ? 0.6 : 1.0)
            
            // Forgot Password
            Button("Forgot Password?") {
                // Handle forgot password
            }
            .font(.subheadline)
            .foregroundColor(Color.accent)
        }
        .slideIn()
    }
}

struct SignUpView: View {
    @StateObject private var authManager = AuthenticationManager.shared
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var isLoading = false
    
    var body: some View {
        VStack(spacing: LayoutConstants.spacingL) {
            VStack(spacing: LayoutConstants.spacingM) {
                Text("Create Account")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(Color.textPrimary)
                
                Text("Join thousands building better habits")
                    .font(.body)
                    .foregroundColor(Color.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            VStack(spacing: LayoutConstants.spacingM) {
                // Name Field
                VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                    Text("Full Name")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textPrimary)
                    
                    TextField("Enter your name", text: $name)
                        .textFieldStyle(VeraTextFieldStyle())
                }
                
                // Email Field
                VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                    Text("Email")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textPrimary)
                    
                    TextField("Enter your email", text: $email)
                        .textFieldStyle(VeraTextFieldStyle())
                }
                
                // Password Field
                VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                    Text("Password")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textPrimary)
                    
                    SecureField("Create a password", text: $password)
                        .textFieldStyle(VeraTextFieldStyle())
                }
                
                // Confirm Password Field
                VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                    Text("Confirm Password")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textPrimary)
                    
                    SecureField("Confirm your password", text: $confirmPassword)
                        .textFieldStyle(VeraTextFieldStyle())
                }
                
                if !password.isEmpty && !confirmPassword.isEmpty && password != confirmPassword {
                    Text("Passwords don't match")
                        .font(.caption)
                        .foregroundColor(Color.warning)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            
            // Sign Up Button
            Button(action: {
                Task {
                    isLoading = true
                    await authManager.signUpWithEmail(email, password: password, name: name)
                    isLoading = false
                }
            }) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .scaleEffect(0.8)
                            .tint(.black)
                    } else {
                        Text("Create Account")
                            .fontWeight(.semibold)
                    }
                }
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    LinearGradient(
                        colors: [Color.accent, Color.accent.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(LayoutConstants.cornerRadiusLarge)
                .shadow(color: Color.accent.opacity(0.3), radius: 10, x: 0, y: 4)
            }
            .disabled(!isFormValid || isLoading)
            .opacity(!isFormValid || isLoading ? 0.6 : 1.0)
            
            // Terms
            Text("By creating an account, you agree to our Terms of Service and Privacy Policy")
                .font(.caption)
                .foregroundColor(Color.textTertiary)
                .multilineTextAlignment(.center)
        }
        .slideIn()
    }
    
    private var isFormValid: Bool {
        !name.isEmpty && 
        !email.isEmpty && 
        email.contains("@") &&
        password.count >= 6 && 
        password == confirmPassword
    }
}

struct VeraTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(LayoutConstants.spacingM)
            .background(Color.surfacePrimary)
            .cornerRadius(LayoutConstants.cornerRadiusMedium)
            .overlay(
                RoundedRectangle(cornerRadius: LayoutConstants.cornerRadiusMedium)
                    .stroke(Color.textTertiary.opacity(0.2), lineWidth: 1)
            )
    }
}

#Preview {
    AuthenticationView()
        .preferredColorScheme(.dark)
}