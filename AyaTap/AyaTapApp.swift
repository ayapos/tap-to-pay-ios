//
//  AyaTapApp.swift
//  AyaTap
//
//  Point d'entrée de l'application
//

import SwiftUI
import Combine

@main
struct AyaTapApp: App {
    
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                if appState.isLoggedIn {
                    AmountInputView()
                } else {
                    LoginView()
                }
            }
        }
    }
    
    
    // MARK: - App State
    
    class AppState: ObservableObject {
        @Published var isLoggedIn: Bool = false
        
        init() {
            // Vérifie si un token existe au démarrage
            isLoggedIn = KeychainManager.shared.isLoggedIn()
            
            if isLoggedIn {
                print("✅ Utilisateur déjà connecté")
            } else {
                print("ℹ️ Aucun utilisateur connecté")
            }
        }
    }
}
