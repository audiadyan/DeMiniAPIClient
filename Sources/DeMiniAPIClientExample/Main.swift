//
//  Example.swift
//  DeMiniAPIClient
//
//  Created by Audi Adyan on 25/10/25.
//

import Foundation
import DeMiniAPIClient

/// Contoh model untuk decode JSON
struct Todo: Decodable {
    let userId: Int
    let id: Int
    let title: String
    let completed: Bool
}

@main
struct DeMiniAPIClientExample {
    static func main() async {
        let client = DeMiniAPIClient()

        // ===== 1) RAW: dapatkan Data + HTTPURLResponse =====
        do {
            let url = URL(string: "https://jsonplaceholder.typicode.com/todos/1")!
            let (data, http) = try await client.get(url) // default Accept: application/json (otomatis)

            print("=== RAW EXAMPLE ===")
            print("Status:", http.statusCode)

            if let obj = try? JSONSerialization.jsonObject(with: data),
               let pretty = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted]),
               let text = String(data: pretty, encoding: .utf8) {
                print("Pretty JSON:\n\(text)")
            } else if let text = String(data: data, encoding: .utf8) {
                print("Body (raw text):\n\(text)")
            } else {
                print("Body length:", data.count)
            }
        } catch {
            print("RAW example failed:", error.localizedDescription)
        }

        // ===== 2) DECODED: langsung decode ke model =====
        do {
            let url = URL(string: "https://jsonplaceholder.typicode.com/todos/1")!
            let (todo, http): (Todo, HTTPURLResponse) = try await client.get(url, as: Todo.self)

            print("\n=== DECODED EXAMPLE ===")
            print("Status:", http.statusCode)
            print("Todo:", todo.id, todo.title, "| completed:", todo.completed)
        } catch {
            print("Decoded example failed:", error.localizedDescription)
        }

        // ===== 3) Custom headers =====
        do {
            let url = URL(string: "https://jsonplaceholder.typicode.com/todos/1")!
            let headers = ["Accept": "application/vnd.api+json"] // override default
            _ = try await client.get(url, headers: headers)
            print("\n=== HEADER OVERRIDE ===")
            print("Request sent with custom Header.")
        } catch {
            print("Failed:", error.localizedDescription)
        }
    }
}
