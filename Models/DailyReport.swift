import Foundation

struct DailyReport: Codable {
    let date: String
    let totalAmount: Int
    let successCount: Int
    let failedCount: Int
    let currency: String
}
//
//  DailyReport.swift
//  AyaTap
//
//  Created by Emrah Ayaz on 01.01.2026.
//

