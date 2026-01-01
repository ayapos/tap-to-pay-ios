//
//  AmountInputView.swift
//  AyaTap
//
//  Écran de saisie du montant à encaisser
//

import SwiftUI

struct AmountInputView: View {

    @State private var amountInCents: Int = 0
    @State private var isProcessing = false
    @State private var errorMessage: String?
    @State private var navigateToPayment = false
    @State private var paymentIntent: PaymentIntentResponse?
    @State private var showHistory = false
    @State private var showTodayReport = false

    private var displayAmount: String {
        let euros = Double(amountInCents) / 100.0
        return String(format: "%.2f", euros)
    }

    private var isValidAmount: Bool {
        amountInCents >= Constants.App.minAmount && amountInCents <= Constants.App.maxAmount
    }

    var body: some View {
        VStack(spacing: 0) {

            // Header
            VStack(spacing: 8) {
                Text("Montant à encaisser")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.gray)

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(displayAmount)
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)

                    Text(Constants.App.currencySymbol)
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(.gray)
                }
                .padding(.vertical, 20)

                Text("Montant min : \(String(format: "%.2f", Double(Constants.App.minAmount) / 100.0))€ - max : \(String(format: "%.2f", Double(Constants.App.maxAmount) / 100.0))€")
                    .font(.system(size: 13))
                    .foregroundColor(.gray.opacity(0.8))
            }
            .padding(.top, 40)
            .padding(.bottom, 20)

            Spacer()

            // Error message
            if let error = errorMessage {
                Text(error)
                    .font(.system(size: 14))
                    .foregroundColor(.red)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
            }

            // Numpad
            VStack(spacing: 12) {
                ForEach(0..<3) { row in
                    HStack(spacing: 12) {
                        ForEach(1..<4) { col in
                            let number = row * 3 + col
                            NumpadButton(number: "\(number)") {
                                addDigit(number)
                            }
                        }
                    }
                }

                HStack(spacing: 12) {
                    NumpadButton(number: "C", backgroundColor: .red.opacity(0.2)) {
                        clear()
                    }

                    NumpadButton(number: "0") {
                        addDigit(0)
                    }

                    NumpadButton(number: "⌫", backgroundColor: .orange.opacity(0.2)) {
                        deleteLastDigit()
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)

            // Pay Button
            Button(action: handlePayment) {
                HStack(spacing: 12) {
                    if isProcessing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: "creditcard.fill")
                            .font(.system(size: 20))
                        Text("Encaisser")
                            .font(.system(size: 20, weight: .semibold))
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: Constants.UI.buttonHeight)
                .background(isValidAmount ? Color.blue : Color.gray.opacity(0.3))
                .foregroundColor(.white)
                .cornerRadius(Constants.UI.cornerRadius)
            }
            .disabled(!isValidAmount || isProcessing)
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {

            // Gauche : Déconnexion
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: logout) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.left")
                        Text("Déconnexion")
                    }
                }
            }

            // Droite : Historique
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showHistory = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "clock.arrow.circlepath")
                        Text("Historique")
                    }
                }
            }

            // Droite : Rapport
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showTodayReport = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "chart.bar.fill")
                        Text("Rapport")
                    }
                }
            }
        }
        .navigationDestination(isPresented: $navigateToPayment) {
            if let intent = paymentIntent {
                TapToPayView(paymentIntent: intent, amount: amountInCents)
            }
        }
        .navigationDestination(isPresented: $showHistory) {
            HistoryView()
        }
        .navigationDestination(isPresented: $showTodayReport) {
            ReportTodayView()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("POP_TO_ROOT"))) { _ in
            amountInCents = 0
            errorMessage = nil
            paymentIntent = nil
            isProcessing = false
            navigateToPayment = false
        }
    }

    // MARK: - Actions

    private func addDigit(_ digit: Int) {
        let newAmount = amountInCents * 10 + digit
        if newAmount <= Constants.App.maxAmount {
            amountInCents = newAmount
            errorMessage = nil
        }
    }

    private func deleteLastDigit() {
        amountInCents = amountInCents / 10
        errorMessage = nil
    }

    private func clear() {
        amountInCents = 0
        errorMessage = nil
    }

    private func logout() {
        KeychainManager.shared.clearAll()
    }

    private func handlePayment() {
        guard isValidAmount else {
            errorMessage = "Montant invalide"
            return
        }

        isProcessing = true
        errorMessage = nil

        Task {
            do {
                let intent = try await APIService.shared.createPaymentIntent(
                    amount: amountInCents,
                    currency: Constants.App.currency
                )

                await MainActor.run {
                    paymentIntent = intent
                    isProcessing = false
                    navigateToPayment = true
                }
            } catch {
                await MainActor.run {
                    isProcessing = false
                    errorMessage = "Erreur lors de la création du paiement"
                }
            }
        }
    }
}

// MARK: - Numpad Button

struct NumpadButton: View {
    let number: String
    var backgroundColor: Color = Color.gray.opacity(0.1)
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(number)
                .font(.system(size: 28, weight: .medium))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity)
                .frame(height: 70)
                .background(backgroundColor)
                .cornerRadius(12)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        AmountInputView()
    }
}

