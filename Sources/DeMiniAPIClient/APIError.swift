//
//  APIError.swift
//  DeMiniAPIClient
//
//  Created by Audi Adyan on 25/10/25.
//

import Foundation

public enum APIError: Error, LocalizedError {
    case invalidResponse
    case httpError(status: Int, data: Data?)
    case encodingFailed(underlying: Error)
    case decodingFailed(underlying: Error)
    
    public var errorDescription: String? {
        switch self {
        case .invalidResponse: return "Invalid URL response."
        case .httpError(let status, _): return "HTTP error with status code: \(status)."
        case .encodingFailed(let underlying): return "Failed to encode request body. \(underlying.localizedDescription)"
        case .decodingFailed(let underlying): return "Failed to decode JSON. \(underlying.localizedDescription)"
        }
    }
}
