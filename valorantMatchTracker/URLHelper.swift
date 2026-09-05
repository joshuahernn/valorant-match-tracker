//
//  URLHelper.swift
//  ApodDemo
//
//  Created by Paul Bonamy on 3/24/26.
//

import Foundation

extension URL {
    func withQueries(_ queries: [String: String]) -> URL {
        var components = URLComponents(url: self, resolvingAgainstBaseURL: true)!
        components.queryItems = queries.map { URLQueryItem(name: $0.key, value: $0.value) }
        return components.url!
    }
}
