import SwiftUI

struct ReportTodayView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var report: DailyReport?
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView("Chargement…")
                } else if let report = report {
                    List {
                        Section("Rapport du jour") {
                            row("Date", report.date)
                            row("Total encaissé", formatAmount(report.totalAmount, currency: report.currency))
                            row("Succès", "\(report.successCount)")
                            row("Échecs", "\(report.failedCount)")
                            row("Devise", report.currency)
                        }
                    }
                } else if let errorMessage = errorMessage {
                    ContentUnavailableView("Erreur", systemImage: "exclamationmark.triangle", description: Text(errorMessage))
                } else {
                    ContentUnavailableView("Aucune donnée", systemImage: "doc.text.magnifyingglass", description: Text("Impossible de charger le rapport."))
                }
            }
            .navigationTitle("Rapport")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Fermer") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await load() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .task {
                await load()
            }
        }
    }

    // MARK: - UI Helpers

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
        }
    }

    private func formatAmount(_ amountMinor: Int, currency: String) -> String {
        // amountMinor = centimes (ex: 20900 => 209.00)
        let value = Double(amountMinor) / 100.0
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: NSNumber(value: value)) ?? "\(value) \(currency)"
    }

    // MARK: - Data

    @MainActor
    private func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            report = try await APIService.shared.getTodayReport()
        } catch {
            report = nil
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }
}
//
//  ReportTodayView.swift
//  AyaTap
//
//  Created by Emrah Ayaz on 01.01.2026.
//

