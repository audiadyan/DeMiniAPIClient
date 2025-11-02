//
//  GetMethod.swift
//  DeMiniAPIClient
//
//  Created by Audi Adyan on 25/10/25.
//

import Foundation

extension DeMiniAPIClient {
    // MARK: - GET (RAW)
    @discardableResult
    public func get(
        _ url: URL,
        headers: HTTPHeaders = [:]
    ) async throws -> (Data, HTTPURLResponse) {
        var request = makeRequest(url: url, method: "GET", headers: headers)
        
        return try await execute(&request)
    }
    
    // MARK: - GET (Decoded)
    public func get<T: Decodable>(
        _ url: URL,
        as type: T.Type,
        headers: HTTPHeaders = [:]
    ) async throws -> (T, HTTPURLResponse) {
        let (data, http) = try await get(url, headers: headers)
        do {
            let value = try JSONDecoder().decode(T.self, from: data)
            return (value, http)
        } catch {
            throw APIError.decodingFailed(underlying: error)
        }
    }
}
