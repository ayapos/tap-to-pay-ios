//
//  APIService.swift
//  AyaTap
//
//  Service de communication avec le backend Node.js
//

import Foundation

final class APIService {

    static let shared = APIService()

    private let baseURL = Constants.API.baseURL
    private let keychain = KeychainManager.shared

    private init() {}

    // MARK: - Authentication

    func login(email: String, password: String) async throws -> LoginResponse {
        let endpoint = baseURL + Constants.API.login
        let request = LoginRequest(email: email, password: password)

        let response: LoginResponse = try await post(endpoint: endpoint, body: request, requiresAuth: false)

        _ = keychain.saveTokens(accessToken: response.accessToken, refreshToken: response.refreshToken)

        print("✅ APIService: Login réussi pour \(response.employee.name)")
        return response
    }

    func getCurrentEmployee() async throws -> Employee {
        let endpoint = baseURL + Constants.API.me
        let response: Employee = try await get(endpoint: endpoint, requiresAuth: true)

        print("✅ APIService: Infos employé récupérées")
        return response
    }

    // MARK: - POS Mobile Session

    func createPOSSession(
        deviceId: String,
        platform: String = "iOS",
        appVersion: String = Constants.App.version
    ) async throws -> POSSessionResponse {
        let endpoint = baseURL + Constants.API.posSession

        let request = POSSessionRequest(
            deviceId: deviceId,
            platform: platform,
            appVersion: appVersion
        )

        let response: POSSessionResponse = try await post(endpoint: endpoint, body: request, requiresAuth: true)

        print("✅ APIService: Session POS créée (expires: \(response.expiresAt))")
        return response
    }

    // MARK: - Payments

    func createPaymentIntent(
        amount: Int,
        currency: String = Constants.App.currency,
        storeId: String? = nil
    ) async throws -> PaymentIntentResponse {
        let endpoint = baseURL + Constants.API.paymentIntents

        let request = PaymentIntentRequest(
            amount: amount,
            currency: currency,
            storeId: storeId
        )

        let response: PaymentIntentResponse = try await post(endpoint: endpoint, body: request, requiresAuth: true)

        print("✅ APIService: Payment intent créé (ID: \(response.transactionId))")
        return response
    }

    func confirmPayment(
        transactionId: String,
        paymentResponse: PaymentResponseData,
        deviceId: String,
        amount: Int,
        currency: String = Constants.App.currency
    ) async throws -> ConfirmedPayment {
        let endpoint = baseURL + Constants.API.paymentConfirm

        let request = PaymentConfirmRequest(
            transactionId: transactionId,
            paymentResponse: paymentResponse,
            deviceId: deviceId,
            amount: amount,
            currency: currency
        )

        let response: PaymentConfirmResponse = try await post(endpoint: endpoint, body: request, requiresAuth: true)

        print("✅ APIService: Paiement confirmé (Status: \(response.payment.status))")
        return response.payment
    }

    func reversalPayment(transactionId: String) async throws -> ReversalResponse {
        let endpoint = baseURL + Constants.API.paymentReversal

        let request = ReversalRequest(transactionId: transactionId)

        let response: ReversalResponse = try await post(endpoint: endpoint, body: request, requiresAuth: true)

        print("✅ APIService: Reversal demandé")
        return response
    }

    func getPaymentHistory(limit: Int = 20, offset: Int = 0, status: String? = nil) async throws -> PaymentHistoryResponse {
        var endpoint = baseURL + Constants.API.paymentHistory + "?limit=\(limit)&offset=\(offset)"
        if let status = status {
            endpoint += "&status=\(status)"
        }

        let response: PaymentHistoryResponse = try await get(endpoint: endpoint, requiresAuth: true)

        print("✅ APIService: Historique récupéré (\(response.payments.count) paiements)")
        return response
    }

    // ✅ NEW: Daily report (Rapport du jour)
    func getTodayReport() async throws -> DailyReport {
        let endpoint = baseURL + Constants.API.paymentReportToday
        let response: DailyReport = try await get(endpoint: endpoint, requiresAuth: true)

        print("✅ APIService: Rapport du jour récupéré (date: \(response.date))")
        return response
    }

    // MARK: - Generic HTTP Methods

    private func get<T: Decodable>(endpoint: String, requiresAuth: Bool) async throws -> T {
        guard let url = URL(string: endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if requiresAuth {
            guard let token = keychain.getAccessToken() else {
                throw APIError.unauthorized
            }
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        return try await performRequest(request)
    }

    private func post<T: Decodable, B: Encodable>(endpoint: String, body: B, requiresAuth: Bool) async throws -> T {
        guard let url = URL(string: endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if requiresAuth {
            guard let token = keychain.getAccessToken() else {
                throw APIError.unauthorized
            }
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        request.httpBody = try JSONEncoder().encode(body)
        return try await performRequest(request)
    }

    private func performRequest<T: Decodable>(_ request: URLRequest) async throws -> T {
        print("🌐 REQUEST:", request.httpMethod ?? "", request.url?.absoluteString ?? "")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        print("📡 API Response: \(httpResponse.statusCode) - \(request.url?.path ?? "")")

        switch httpResponse.statusCode {
        case 200...299:
            do {
                return try JSONDecoder().decode(T.self, from: data)
            } catch {
                print("❌ Decode error: \(error)")
                if let json = try? JSONSerialization.jsonObject(with: data) {
                    print("📄 Response JSON: \(json)")
                }
                throw APIError.decodingError(error)
            }
        case 401, 403:
            // Token invalide/expiré -> on force logout
            KeychainManager.shared.clearAll()
            throw APIError.unauthorized

        case 400...499:
            throw APIError.clientError(httpResponse.statusCode)

        case 500...599:
            throw APIError.serverError(httpResponse.statusCode)
        default:
            throw APIError.unknownError(httpResponse.statusCode)
        }
    }
}

// MARK: - API Error

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case unauthorized
    case clientError(Int)
    case serverError(Int)
    case unknownError(Int)
    case decodingError(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL invalide"
        case .invalidResponse:
            return "Réponse invalide du serveur"
        case .unauthorized:
            return "Non autorisé. Veuillez vous reconnecter."
        case .clientError(let code):
            return "Erreur client (\(code))"
        case .serverError(let code):
            return "Erreur serveur (\(code))"
        case .unknownError(let code):
            return "Erreur inconnue (\(code))"
        case .decodingError(let error):
            return "Erreur de décodage : \(error.localizedDescription)"
        case .networkError(let error):
            return "Erreur réseau : \(error.localizedDescription)"
        }
    }
}

// MARK: - POS Session Models

struct POSSessionRequest: Codable {
    let deviceId: String
    let platform: String
    let appVersion: String
}

struct POSSessionResponse: Codable {
    let sessionToken: String
    let sessionId: String
    let expiresAt: String
}

