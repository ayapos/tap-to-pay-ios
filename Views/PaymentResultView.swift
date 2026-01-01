//
//  PaymentResultView.swift
//  AyaTap
//
//  Écran de résultat du paiement (succès ou échec)
//

import SwiftUI
import UIKit

struct PaymentResultView: View {

    let payment: ConfirmedPayment
    let amount: Int   // montant en centimes (pour afficher le montant)

    @Environment(\.dismiss) private var dismiss

    private var isSuccess: Bool {
        payment.status.lowercased() == "success"
    }

    private var formattedAmount: String {
        let value = Double(amount) / 100.0
        return String(format: "%.2f %@", value, Constants.App.currencySymbol)
    }

    private var displayDate: String {
        if let confirmedAt = payment.confirmedAt,
           let date = ISO8601DateFormatter().date(from: confirmedAt) {
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            formatter.timeStyle = .short
            formatter.locale = Locale(identifier: "fr_FR")
            return formatter.string(from: date)
        }
        return payment.confirmedAt ?? "-"
    }

    var body: some View {
        ZStack {
            (isSuccess ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(isSuccess ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
                        .frame(width: 140, height: 140)

                    Image(systemName: isSuccess ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(isSuccess ? .green : .red)
                }
                .padding(.bottom, 30)

                Text(isSuccess ? "Paiement réussi !" : "Paiement échoué")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(isSuccess ? .green : .red)
                    .padding(.bottom, 8)

                Text(formattedAmount)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                    .padding(.bottom, 40)

                VStack(spacing: 0) {

                    DetailRow(
                        icon: "number",
                        label: "Transaction",
                        value: payment.transactionId
                    )

                    Divider().padding(.horizontal, 20)

                    DetailRow(
                        icon: "clock",
                        label: "Date & Heure",
                        value: displayDate
                    )

                    if let pspRef = payment.pspReference {
                        Divider().padding(.horizontal, 20)

                        DetailRow(
                            icon: "doc.text",
                            label: "Référence PSP",
                            value: pspRef
                        )
                    }

                    if let deviceId = payment.deviceId {
                        Divider().padding(.horizontal, 20)

                        DetailRow(
                            icon: "iphone",
                            label: "Device",
                            value: deviceId
                        )
                    }

                    if let employeeId = payment.employeeId {
                        Divider().padding(.horizontal, 20)

                        DetailRow(
                            icon: "person",
                            label: "Employé",
                            value: employeeId
                        )
                    }
                }
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
                .padding(.horizontal, 20)

                Spacer()

                VStack(spacing: 12) {

                    Button(action: newPayment) {
                        HStack(spacing: 12) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 20))
                            Text("Nouveau paiement")
                                .font(.system(size: 18, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: Constants.UI.buttonHeight)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(Constants.UI.cornerRadius)
                    }

                    if isSuccess {
                        Button(action: shareReceipt) {
                            HStack(spacing: 12) {
                                Image(systemName: "square.and.arrow.up")
                                    .font(.system(size: 18))
                                Text("Partager le reçu")
                                    .font(.system(size: 16, weight: .medium))
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.gray.opacity(0.1))
                            .foregroundColor(.blue)
                            .cornerRadius(Constants.UI.cornerRadius)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .navigationBarBackButtonHidden(true)

        // ✅ NEW: Retour automatique après succès
        .onAppear {
            guard isSuccess else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                // on remonte à l'écran montant + reset
                NotificationCenter.default.post(name: NSNotification.Name("POP_TO_ROOT"), object: nil)
            }
        }
    }

    // MARK: - Actions

    private func newPayment() {
        // 1) ferme l’écran résultat
        dismiss()
        // 2) dit à l’écran Montant de se reset + revenir prêt pour un nouveau paiement
        NotificationCenter.default.post(name: NSNotification.Name("POP_TO_ROOT"), object: nil)
    }

    private func shareReceipt() {
        let receiptText = """
        AYATAP - Reçu de paiement

        Montant: \(formattedAmount)
        Transaction: \(payment.transactionId)
        Date: \(displayDate)
        Statut: \(payment.status)
        """

        let activityVC = UIActivityViewController(activityItems: [receiptText], applicationActivities: nil)

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
}

// MARK: - Detail Row Component

struct DetailRow: View {
    let icon: String
    let label: String
    let value: String
    var valueColor: Color = .primary

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.blue)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.system(size: 13))
                    .foregroundColor(.gray)

                Text(value)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(valueColor)
            }

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

// MARK: - Preview

#Preview("Success") {
    NavigationStack {
        PaymentResultView(
            payment: ConfirmedPayment(
                id: "pay_1",
                transactionId: "txn_123",
                status: "success",
                pspReference: "MOCK_PSP_REF_123456",
                employeeId: "emp_1",
                deviceId: "dev_1",
                confirmedAt: ISO8601DateFormatter().string(from: Date())
            ),
            amount: 5000
        )
    }
}

#Preview("Failed") {
    NavigationStack {
        PaymentResultView(
            payment: ConfirmedPayment(
                id: "pay_2",
                transactionId: "txn_456",
                status: "failed",
                pspReference: nil,
                employeeId: "emp_1",
                deviceId: "dev_1",
                confirmedAt: ISO8601DateFormatter().string(from: Date())
            ),
            amount: 2500
        )
    }
}

