import SwiftUI

struct HistoryView: View {
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var payments: [Payment] = []

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            if isLoading {
                ProgressView("Chargement...")
            } else {
                List {
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }

                    ForEach(payments) { p in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(p.formattedAmount)
                                    .font(.headline)
                                Spacer()
                                Text(p.status.uppercased())
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.black.opacity(0.06))
                                    .cornerRadius(8)
                            }

                            Text(p.transactionId)
                                .font(.caption)
                                .foregroundColor(.secondary)

                            Text(p.displayDate)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 6)
                    }
                }
                .refreshable {
                    await loadHistory()
                }
            }
        }
        .navigationTitle("Historique")
        .onAppear {
            Task { await loadHistory() }
        }
    }

    @MainActor
    private func loadHistory() async {
        isLoading = true
        errorMessage = nil
        do {
            let resp = try await APIService.shared.getPaymentHistory(limit: 50, offset: 0, status: nil)
            payments = resp.payments
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
//
//  HistoryView.swift
//  AyaTap
//
//  Created by Emrah Ayaz on 31.12.2025.
//

