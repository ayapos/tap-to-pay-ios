//
//  Payment.swift
//  AyaTap
//
//  Modèles pour les paiements et transactions
//

import Foundation

// MARK: - Payment Intent Request

struct PaymentIntentRequest: Codable {
    let amount: Int // Montant en centimes
    let currency: String
    let storeId: String?
    
    enum CodingKeys: String, CodingKey {
        case amount
        case currency
        case storeId = "storeId"
    }
}

// MARK: - Payment Intent Response

struct PaymentIntentResponse: Codable {
    let transactionId: String
    let paymentRequest: PaymentRequest
    let metadata: PaymentMetadata?
    
    enum CodingKeys: String, CodingKey {
        case transactionId
        case paymentRequest
        case metadata
    }
}

// MARK: - Payment Request (Terminal API format)

struct PaymentRequest: Codable {
    let saleToPOIRequest: SaleToPOIRequest
    
    enum CodingKeys: String, CodingKey {
        case saleToPOIRequest = "SaleToPOIRequest"
    }
}

struct SaleToPOIRequest: Codable {
    let paymentRequest: ActualPaymentRequest
    
    enum CodingKeys: String, CodingKey {
        case paymentRequest = "PaymentRequest"
    }
}

struct ActualPaymentRequest: Codable {
    let saleData: SaleData
    let paymentTransaction: PaymentTransaction
    
    enum CodingKeys: String, CodingKey {
        case saleData = "SaleData"
        case paymentTransaction = "PaymentTransaction"
    }
}

struct SaleData: Codable {
    let saleTransactionID: SaleTransactionID
    
    enum CodingKeys: String, CodingKey {
        case saleTransactionID = "SaleTransactionID"
    }
}

struct SaleTransactionID: Codable {
    let transactionID: String
    let timestamp: String
    
    enum CodingKeys: String, CodingKey {
        case transactionID = "TransactionID"
        case timestamp = "TimeStamp"
    }
}

struct PaymentTransaction: Codable {
    let amountsReq: AmountsReq
    
    enum CodingKeys: String, CodingKey {
        case amountsReq = "AmountsReq"
    }
}

struct AmountsReq: Codable {
    let currency: String
    let requestedAmount: Double
    
    enum CodingKeys: String, CodingKey {
        case currency = "Currency"
        case requestedAmount = "RequestedAmount"
    }
}

// MARK: - Payment Metadata

struct PaymentMetadata: Codable {
    let createdAt: String?
    let employeeId: String?
    let merchantAccount: String?
}

// MARK: - Payment Confirm Request

// MARK: - Payment Confirm Request

struct PaymentConfirmRequest: Codable {
    let transactionId: String
    let paymentResponse: PaymentResponseData
    let deviceId: String
    let amount: Int
    let currency: String
}

// MARK: - Payment Response Data

struct PaymentResponseData: Codable {
    let status: String
    let pspReference: String?
    let resultCode: String?
    let additionalData: [String: String]?
}

// MARK: - Payment History Item

struct Payment: Codable, Identifiable , Hashable {
    let id: String
    let transactionId: String
    let amount: Int // en centimes
    let currency: String
    let status: String
    let paymentMethod: String?
    let cardSummary: String?
    let pspReference: String?
    let errorCode: String?
    let errorMessage: String?
    let createdAt: String
    let completedAt: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case transactionId = "transaction_id"
        case amount
        case currency
        case status
        case paymentMethod = "payment_method"
        case cardSummary = "card_summary"
        case pspReference = "psp_reference"
        case errorCode = "error_code"
        case errorMessage = "error_message"
        case createdAt = "created_at"
        case completedAt = "completed_at"
    }
    
    // MARK: - Computed Properties
    
    var formattedAmount: String {
        let amountInEuros = Double(amount) / 100.0
        return String(format: "%.2f %@", amountInEuros, Constants.App.currencySymbol)
    }
    
    var paymentStatus: Constants.PaymentStatus {
        return Constants.PaymentStatus(rawValue: status) ?? .error
    }
    
    var isSuccess: Bool {
        return paymentStatus.isSuccess
    }
    
    var displayDate: String {
        guard let date = ISO8601DateFormatter().date(from: createdAt) else {
            return createdAt
        }
        
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: date)
    }
}

// MARK: - Payment History Response

struct PaymentHistoryResponse: Codable {
    let payments: [Payment]
    let total: Int
}

// MARK: - Reversal Request

struct ReversalRequest: Codable {
    let transactionId: String
}

// MARK: - Reversal Response

struct ReversalResponse: Codable {
    let success: Bool
    let reversalId: String?
    let message: String?
}

// MARK: - Confirm Payment Response (matches backend JSON)

struct PaymentConfirmResponse: Codable {
    let message: String
    let payment: ConfirmedPayment
}

struct ConfirmedPayment: Codable, Identifiable, Hashable {
    let id: String
    let transactionId: String
    let status: String
    let pspReference: String?
    let employeeId: String?
    let deviceId: String?
    let confirmedAt: String?
}
