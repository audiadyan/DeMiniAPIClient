//
//  APIMethodDelete.swift
//  DeMiniAPIClient
//
//  Created by Audi Adyan on 25/10/25.
//

import Foundation

extension DeMiniAPIClient {
    // MARK: - DELETE (RAW, no body)
    @discardableResult
    public func delete(
        _ url: URL,
        headers: HTTPHeaders = [:]
    ) async throws -> (Data, HTTPURLResponse) {
        var request = makeRequest(url: url, method: "DELETE", headers: headers)
        return try await execute(&request)
    }
    
    // MARK: - DELETE (Decoded, no body)
    public func delete<T: Decodable>(
        _ url: URL,
        as type: T.Type,
        headers: HTTPHeaders = [:],
    ) async throws -> (T, HTTPURLResponse) {
        let (data, http) = try await delete(url, headers: headers)
        
        // Banyak API balas 204/empty body untuk DELETE.
        // Agar tetap nyaman, jika body kosong kita coba decode dari "{}".
        let payload = data.isEmpty ? Data("{}".utf8) : data
        
        do {
            return (try JSONDecoder().decode(T.self, from: payload), http)
        } catch {
            throw APIError.decodingFailed(underlying: error)
        }
    }
    
    // RAW
    @discardableResult
    public func delete(
        _ url: URL,
        jsonObject: Any,
        headers: HTTPHeaders = [:],
        options: JSONSerialization.WritingOptions = []
    ) async throws -> (Data, HTTPURLResponse) {
        guard JSONSerialization.isValidJSONObject(jsonObject) else {
            let err = NSError(domain: "DeMiniAPIClient", code: -1,
                              userInfo: [NSLocalizedDescriptionKey: "Object is not a valid JSON structure."])
            throw APIError.encodingFailed(underlying: err)
        }
        let body = try JSONSerialization.data(withJSONObject: jsonObject, options: options)
        
        var request = makeRequest(url: url, method: "DELETE", headers: headers)
        request.httpBody = body
        return try await execute(&request)
    }
    
    // Decoded
    public func delete<T: Decodable>(
        _ url: URL,
        jsonObject: Any,
        as type: T.Type,
        headers: HTTPHeaders = [:],
        options: JSONSerialization.WritingOptions = [],
    ) async throws -> (T, HTTPURLResponse) {
        let (data, http) = try await delete(url, jsonObject: jsonObject, headers: headers, options: options)
        let payload = data.isEmpty ? Data("{}".utf8) : data
        do { return (try JSONDecoder().decode(T.self, from: payload), http) }
        catch { throw APIError.decodingFailed(underlying: error) }
    }
}
