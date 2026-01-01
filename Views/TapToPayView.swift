//
//  TapToPayView.swift
//  AyaTap
//
//  Écran Tap to Pay (NFC)
//  TODO: Intégrer le vrai SDK Adyen POS Mobile
//

import SwiftUI
import UIKit

struct TapToPayView: View {

    // Inputs
    let paymentIntent: PaymentIntentResponse
    let amount: Int   // montant en centimes

    // UI State
    @State private var paymentStatus: PaymentProcessingStatus = .initializing
    @State private var paymentResult: ConfirmedPayment?
    @State private var errorMessage: String?

    @Environment(\.dismiss) private var dismiss

    // Computed
    private var formattedAmount: String {
        let value = Double(amount) / 100.0
        return String(format: "%.2f", value)
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.95).ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer()

                statusIcon
                    .font(.system(size: 80))
                    .foregroundColor(statusColor)

                VStack(spacing: 12) {
                    Text(statusTitle)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)

                    Text(statusMessage)
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }

                if paymentStatus != .success {
                    VStack(spacing: 8) {
                        Text("Montant")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.6))

                        Text("\(formattedAmount) \(Constants.App.currencySymbol)")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(.top, 20)
                }

                Spacer()

                if paymentStatus == .waitingForCard {
                    Button(action: cancelPayment) {
                        Text("Annuler")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.red.opacity(0.8))
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            startPaymentProcess()
        }
        .navigationDestination(item: $paymentResult) { result in
            PaymentResultView(payment: result, amount: amount)
        }
    }

    // MARK: - UI Components

    private var statusIcon: Image {
        switch paymentStatus {
        case .initializing:
            return Image(systemName: "hourglass")
        case .waitingForCard:
            return Image(systemName: "wave.3.right")
        case .processing:
            return Image(systemName: "arrow.triangle.2.circlepath")
        case .success:
            return Image(systemName: "checkmark.circle.fill")
        case .failed:
            return Image(systemName: "xmark.circle.fill")
        }
    }

    private var statusColor: Color {
        switch paymentStatus {
        case .initializing, .processing:
            return .blue
        case .waitingForCard:
            return .white
        case .success:
            return .green
        case .failed:
            return .red
        }
    }

    private var statusTitle: String {
        switch paymentStatus {
        case .initializing:
            return "Initialisation..."
        case .waitingForCard:
            return "Approchez la carte"
        case .processing:
            return "Traitement..."
        case .success:
            return "Paiement réussi !"
        case .failed:
            return "Paiement échoué"
        }
    }

    private var statusMessage: String {
        switch paymentStatus {
        case .initializing:
            return "Préparation du terminal de paiement"
        case .waitingForCard:
            return "Maintenez la carte près de l'iPhone jusqu'au bip"
        case .processing:
            return "Traitement du paiement en cours..."
        case .success:
            return "La transaction a été effectuée avec succès"
        case .failed:
            return errorMessage ?? "Une erreur s'est produite"
        }
    }

    // MARK: - Payment Process

    private func startPaymentProcess() {
        Task {
            // 1) Initialisation
            await MainActor.run { paymentStatus = .initializing }
            try? await Task.sleep(nanoseconds: 1_500_000_000)

            // 2) Attente carte
            await MainActor.run { paymentStatus = .waitingForCard }
            try? await Task.sleep(nanoseconds: 3_000_000_000)

            // 3) Traitement
            await MainActor.run { paymentStatus = .processing }
            try? await Task.sleep(nanoseconds: 1_500_000_000)

            // 4) Confirmation backend (simulation)
            await confirmPayment()
        }
    }

    private func confirmPayment() async {
        do {
            let simulatedResponse = PaymentResponseData(
                status: "success",
                pspReference: "PSP-\(UUID().uuidString.prefix(8))",
                resultCode: "Authorised",
                additionalData: [
                    "cardSummary": "•••• 1234",
                    "paymentMethod": "visa"
                ]
            )

            let deviceId = UIDevice.current.identifierForVendor?.uuidString ?? "unknown"

            let payment = try await APIService.shared.confirmPayment(
                transactionId: paymentIntent.transactionId,
                paymentResponse: simulatedResponse,
                deviceId: deviceId,
                amount: amount
            )

            await MainActor.run {
                paymentStatus = .success
                paymentResult = payment   // ceci déclenche la navigation
            }

        } catch {
            await MainActor.run {
                paymentStatus = .failed
                errorMessage = error.localizedDescription
            }

            // Revenir après 3 secondes
            Task {
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                await MainActor.run { dismiss() }
            }
        }
    }

    private func cancelPayment() {
        dismiss()
    }
}

// MARK: - Payment Processing Status

enum PaymentProcessingStatus {
    case initializing
    case waitingForCard
    case processing
    case success
    case failed
}

// MARK: - Preview

#Preview {
    NavigationStack {
        TapToPayView(
            paymentIntent: PaymentIntentResponse(
                transactionId: "TEST-123",
                paymentRequest: PaymentRequest(
                    saleToPOIRequest: SaleToPOIRequest(
                        paymentRequest: ActualPaymentRequest(
                            saleData: SaleData(
                                saleTransactionID: SaleTransactionID(
                                    transactionID: "TEST-123",
                                    timestamp: "2024-12-30T10:00:00Z"
                                )
                            ),
                            paymentTransaction: PaymentTransaction(
                                amountsReq: AmountsReq(
                                    currency: "CHF",
                                    requestedAmount: 50.0
                                )
                            )
                        )
                    )
                ),
                metadata: nil
            ),
            amount: 5000
        )
    }
}

