//
//  MockNetworkManager.swift
//  NewsCaseTests
//
//  Created by Missy on 26.12.2025.
//

import Foundation
@testable import NewsCase

final class MockNetworkManager: NetworkManagerProtocol {
    var isFetchCalled = false
    var mockResponse: NewsResponse?

    func fetchTopHeadlines(page: Int) async throws -> NewsResponse {
        isFetchCalled = true
        if let response = mockResponse { return response }
        throw NSError(domain: "test", code: 0)
    }

    func searchNews(query: String, page: Int, date: String?, sortBy: String?) async throws -> NewsResponse {
        return try await fetchTopHeadlines(page: page)
    }
}


