//
//  Employee.swift
//  AyaTap
//
//  Modèle représentant un employé/caissier
//

import Foundation

// MARK: - Employee

struct Employee: Codable, Identifiable {
    let id: String
    let email: String
    let name: String
    let role: String
}

// MARK: - Login Request

struct LoginRequest: Codable {
    let email: String
    let password: String
}

// MARK: - Login Response

struct LoginResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let employee: Employee
}
