//
//  APIHelper.swift
//  DeMiniAPIClient
//
//  Created by Audi Adyan on 25/10/25.
//

import Foundation

extension DeMiniAPIClient {
    // MARK: - POST (RAW, body sebagai Data)
    @discardableResult
    private func post(
        _ url: URL,
        headers: HTTPHeaders = [:],
        body: Data? = nil
    ) async throws -> (Data, HTTPURLResponse) {
        var request = makeRequest(url: url, method: "POST", headers: headers)
        
        if let body {
            request.httpBody = body
        }
        return try await execute(&request)
    }
    
    // MARK: - POST (Dictionary / Array Params)
    @discardableResult
    public func post(
        _ url: URL,
        jsonObject: Any,
        headers: HTTPHeaders = [:],
        options: JSONSerialization.WritingOptions = []
    ) async throws -> (Data, HTTPURLResponse) {
        guard JSONSerialization.isValidJSONObject(jsonObject) else {
            let err = NSError(
                domain: "DeMiniAPIClient",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Object is not a valid JSON structure."]
            )
            throw APIError.encodingFailed(underlying: err)
        }

        // Serialize ke Data
        let data: Data
        do {
            data = try JSONSerialization.data(withJSONObject: jsonObject, options: options)
        } catch {
            throw APIError.encodingFailed(underlying: error)
        }

        // Reuse POST Data-based
        return try await post(url, headers: headers, body: data)
    }
    
    // MARK: - POST (Dictionary / Array Params -> JSON)
    @discardableResult
    public func post<T: Decodable>(
        _ url: URL,
        jsonObject: Any,
        as type: T.Type,
        headers: HTTPHeaders = [:],
        options: JSONSerialization.WritingOptions = []
    ) async throws -> (T, HTTPURLResponse) {
        let (data, http) = try await post(url, jsonObject: jsonObject, headers: headers, options: options)
        do { return (try JSONDecoder().decode(T.self, from: data), http) }
        catch { throw APIError.decodingFailed(underlying: error) }
    }
    
    // MARK: - POST (RAW)
    @discardableResult
    public func post<E: Encodable>(
        _ url: URL,
        json body: E,
        headers: HTTPHeaders = [:]
    ) async throws -> (Data, HTTPURLResponse) {
        do {
            let data = try JSONEncoder().encode(body)
            return try await post(url, headers: headers, body: data)
        } catch {
            throw APIError.encodingFailed(underlying: error)
        }
    }
    
    // MARK: - POST (Decoded, body Encodable → JSON)
    public func post<E: Encodable, T: Decodable>(
        _ url: URL,
        json body: E,
        as type: T.Type,
        headers: HTTPHeaders = [:]
    ) async throws -> (T, HTTPURLResponse) {
        let (data, http) = try await post(url, json: body, headers: headers)
        do { return (try JSONDecoder().decode(T.self, from: data), http) }
        catch { throw APIError.decodingFailed(underlying: error) }
    }
}
