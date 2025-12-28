//
//  API.swift
//  flavortown-ios
//
//  Created by divpreet singh on 26/12/2025.
//

import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case httpStatus(Int, body: String)
    case decodingFailed(String)

    var errorDescription: String? {
        switch self {
        case.invalidURL: return "invalid url"
        case .httpStatus(let code, let body):
            return "HTTP - \(code) - \(body)"
        case .decodingFailed(let message):
            return message
        }
    }
}

struct API {
    let apiKey: String
    private let baseURL = URL(string: "https://flavortown.hackclub.com")!

    private static let projectID = 2338
    
    private var trimmedKey: String{
        apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    func get<T: Decodable>(_ path: String, queryItems: [URLQueryItem] = []) async throws -> T {
        var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)
        if !queryItems.isEmpty {
            components?.queryItems = queryItems
        }

        guard let url = components?.url else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("Bearer \(trimmedKey)", forHTTPHeaderField: "Authorization")
        
        request.setValue("true", forHTTPHeaderField: "X-Flavortown-Ext-\(Self.projectID)")
        

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw APIError.httpStatus(-1, body: "No HTTP response")
        }

        guard (200...299).contains(http.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw APIError.httpStatus(http.statusCode, body: body)
        }

        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(T.self, from: data)
        } catch {
            let raw = String(data: data, encoding: .utf8) ?? ""
            print("decoding - \(url.absoluteString)\n\(raw)")
            throw APIError.decodingFailed(error.localizedDescription)
        }
    }
}
