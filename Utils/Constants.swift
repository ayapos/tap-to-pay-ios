//
//  Constants.swift
//  AyaTap
//
//  Configuration centralisée de l'application
//

import Foundation
import SwiftUI

struct Constants {

    // MARK: - API Configuration
    struct API {
        // ⚠️ IMPORTANT: Change cette URL par l'adresse de ton backend
        static let baseURL = "http://172.20.10.4:3000"

        // Endpoints
        static let login = "/auth/login"
        static let me = "/auth/me"
        static let posSession = "/posmobile/session"
        static let paymentIntents = "/payments/intents"
        static let paymentConfirm = "/payments/confirm"
        static let paymentReversal = "/payments/reversal"
        static let paymentHistory = "/payments/history"

        // ✅ Rapport du jour
        static let paymentReportToday = "/payments/report/today"

        // Timeouts (en secondes)
        static let requestTimeout: TimeInterval = 30
        static let paymentTimeout: TimeInterval = 60
    }

    // MARK: - Keychain Keys
    struct Keychain {
        static let accessToken = "ayatap.accessToken"
        static let refreshToken = "ayatap.refreshToken"
        static let employeeId = "ayatap.employeeId"
    }

    // MARK: - App Configuration
    struct App {
        static let name = "AyaTap"
        nonisolated static let version = "1.0.0"
        nonisolated static let currency = "CHF"
        static let currencySymbol = "CHF"

        // Montants min/max (en centimes)
        static let minAmount = 100       // 1.00
        static let maxAmount = 999999    // 9999.99
    }

    // MARK: - Adyen Configuration
    struct Adyen {
        static let merchantAccount = "Ayapos"
        static let environment = "TEST" // "TEST" ou "LIVE"
    }

    // MARK: - UI Configuration
    struct UI {
        static let cornerRadius: CGFloat = 12
        static let buttonHeight: CGFloat = 56
        static let spacing: CGFloat = 16
        static let animationDuration: Double = 0.3
    }

    // MARK: - Payment Status
    enum PaymentStatus: String, Codable {
        case pending = "pending"
        case processing = "processing"
        case success = "success"
        case declined = "declined"
        case error = "error"
        case timeout = "timeout"
        case cancelled = "cancelled"

        var displayText: String {
            switch self {
            case .pending: return "En attente"
            case .processing: return "Traitement en cours"
            case .success: return "Paiement réussi"
            case .declined: return "Paiement refusé"
            case .error: return "Erreur"
            case .timeout: return "Délai dépassé"
            case .cancelled: return "Annulé"
            }
        }

        var isSuccess: Bool { self == .success }
        var isFailure: Bool { [.declined, .error, .timeout].contains(self) }
    }
}

