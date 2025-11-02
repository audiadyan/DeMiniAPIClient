// The Swift Programming Language
// https://docs.swift.org/swift-book


import Foundation

public typealias HTTPHeaders = [String: String]

public struct DeMiniAPIClient {
    private let session: URLSession
    private var defaultHeaders: HTTPHeaders = [
        "Content-Type": "application/json",
        "Accept": "application/json"
    ]
    
    public init(
        session: URLSession = .shared,
        defaultHeaders: HTTPHeaders = [:],
    ) {
        self.session = session
        
        for (key, value) in defaultHeaders {
            self.defaultHeaders[key] = value
        }
    }
    
    // MARK: - Helpers
    func makeRequest(url: URL, method: String, headers: HTTPHeaders) -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = method
        
        let mergedHeaders = mergeHttpHeaders(from: headers, base: defaultHeaders)
        applyHttpHeaderToRequest(headers: mergedHeaders, to: &request)
        
        return request
    }
    
    func execute(_ request: inout URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200...299).contains(http.statusCode) else { throw APIError.httpError(status: http.statusCode, data: data) }
        return (data, http)
    }
    
    private func mergeHttpHeaders(from newHeaders: HTTPHeaders, base baseHeaders: HTTPHeaders) -> HTTPHeaders {
        var merge = baseHeaders
        for (key, value) in newHeaders {
            merge[key] = value
        }
        return merge
    }
    
    private func applyHttpHeaderToRequest(headers: HTTPHeaders, to request: inout URLRequest) {
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
    }
}
