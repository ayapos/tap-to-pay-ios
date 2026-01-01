//
//  KeychainManager.swift
//  AyaTap
//
//  Gestion sécurisée du stockage des tokens dans le Keychain
//

import Foundation
import Security

class KeychainManager {
    
    static let shared = KeychainManager()
    
    private init() {}
    
    // MARK: - Save
    
    /// Sauvegarde une valeur dans le Keychain
    func save(_ value: String, forKey key: String) -> Bool {
        guard let data = value.data(using: .utf8) else {
            print("❌ KeychainManager: Impossible de convertir la valeur en Data")
            return false
        }
        
        // Supprime l'ancienne valeur si elle existe
        delete(forKey: key)
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        let status = SecItemAdd(query as CFDictionary, nil)
        
        if status == errSecSuccess {
            print("✅ KeychainManager: Valeur sauvegardée pour \(key)")
            return true
        } else {
            print("❌ KeychainManager: Erreur lors de la sauvegarde (\(status))")
            return false
        }
    }
    
    // MARK: - Retrieve
    
    /// Récupère une valeur du Keychain
    func get(forKey key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecSuccess,
           let data = result as? Data,
           let value = String(data: data, encoding: .utf8) {
            print("✅ KeychainManager: Valeur récupérée pour \(key)")
            return value
        } else if status == errSecItemNotFound {
            print("⚠️ KeychainManager: Aucune valeur trouvée pour \(key)")
            return nil
        } else {
            print("❌ KeychainManager: Erreur lors de la récupération (\(status))")
            return nil
        }
    }
    
    // MARK: - Delete
    
    /// Supprime une valeur du Keychain
    func delete(forKey key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        
        if status == errSecSuccess || status == errSecItemNotFound {
            print("✅ KeychainManager: Valeur supprimée pour \(key)")
            return true
        } else {
            print("❌ KeychainManager: Erreur lors de la suppression (\(status))")
            return false
        }
    }
    
    // MARK: - Clear All
    
    /// Supprime toutes les données AyaTap du Keychain (déconnexion)
    func clearAll() {
        delete(forKey: Constants.Keychain.accessToken)
        delete(forKey: Constants.Keychain.refreshToken)
        delete(forKey: Constants.Keychain.employeeId)
        print("🗑️ KeychainManager: Toutes les données ont été supprimées")
    }
    
    // MARK: - Token Management
    
    /// Sauvegarde les tokens d'authentification
    func saveTokens(accessToken: String, refreshToken: String) -> Bool {
        let accessSaved = save(accessToken, forKey: Constants.Keychain.accessToken)
        let refreshSaved = save(refreshToken, forKey: Constants.Keychain.refreshToken)
        return accessSaved && refreshSaved
    }
    
    /// Récupère le token d'accès
    func getAccessToken() -> String? {
        return get(forKey: Constants.Keychain.accessToken)
    }
    
    /// Récupère le token de rafraîchissement
    func getRefreshToken() -> String? {
        return get(forKey: Constants.Keychain.refreshToken)
    }
    
    /// Vérifie si l'utilisateur est connecté (token existe)
    func isLoggedIn() -> Bool {
        return getAccessToken() != nil
    }
}
