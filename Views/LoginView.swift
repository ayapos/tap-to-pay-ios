//
//  LoginView.swift
//  AyaTap
//
//  Écran de connexion
//

import SwiftUI

struct LoginView: View {

    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var isLoggedIn = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color.blue.opacity(0.8), Color.blue.opacity(0.4)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 30) {

                    Spacer()

                    // Logo + Titre
                    VStack(spacing: 12) {

                        // ✅ Logo AyaTap (Asset). Si pas encore d'image, tu verras l'icône système.
                        ZStack {
                            Image("AyaTapLogo")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 110, height: 110)

                            // Fallback (visible si l'asset est vide / non trouvé)
                            Image(systemName: "creditcard.circle.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 100, height: 100)
                                .foregroundColor(.white)
                                .opacity(0.25)
                        }
                        .padding(.bottom, 6)

                        Text("AyaTap")
                            .font(.system(size: 42, weight: .bold))
                            .foregroundColor(.white)

                        Text("Tap to Pay")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding(.bottom, 40)

                    // Form
                    VStack(spacing: 16) {

                        // Email
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))

                            TextField("", text: $email)
                                .textFieldStyle(CustomTextFieldStyle())
                                .textContentType(.emailAddress)
                                .autocapitalization(.none)
                                .keyboardType(.emailAddress)
                                .disabled(isLoading)
                        }

                        // Password
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Mot de passe")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))

                            SecureField("", text: $password)
                                .textFieldStyle(CustomTextFieldStyle())
                                .textContentType(.password)
                                .disabled(isLoading)
                        }

                        // Error message
                        if let error = errorMessage {
                            Text(error)
                                .font(.system(size: 14))
                                .foregroundColor(.red)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(Color.white.opacity(0.9))
                                .cornerRadius(8)
                        }

                        // Login Button
                        Button(action: handleLogin) {
                            HStack(spacing: 12) {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                                } else {
                                    Text("Se connecter")
                                        .font(.system(size: 18, weight: .semibold))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: Constants.UI.buttonHeight)
                            .background(Color.white)
                            .foregroundColor(.blue)
                            .cornerRadius(Constants.UI.cornerRadius)
                        }
                        .disabled(isLoading || email.isEmpty || password.isEmpty)
                        .opacity((email.isEmpty || password.isEmpty) ? 0.6 : 1.0)
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, 32)

                    Spacer()

                    // Version info
                    Text("Version \(Constants.App.version)")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.bottom, 20)
                }
            }
            .navigationDestination(isPresented: $isLoggedIn) {
                AmountInputView()
            }
        }
    }

    // MARK: - Actions

    private func handleLogin() {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Veuillez remplir tous les champs"
            return
        }

        isLoading = true
        errorMessage = nil

        Task {
            do {
                let response = try await APIService.shared.login(email: email, password: password)

                await MainActor.run {
                    print("✅ Login réussi : \(response.employee.name)")
                    isLoading = false
                    isLoggedIn = true
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = "Identifiants incorrects"
                    print("❌ Erreur login : \(error.localizedDescription)")
                }
            }
        }
    }
}

// MARK: - Custom TextField Style

struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(16)
            .background(Color.white.opacity(0.95))
            .cornerRadius(Constants.UI.cornerRadius)
            .font(.system(size: 16))
    }
}

// MARK: - Preview

#Preview {
    LoginView()
}

