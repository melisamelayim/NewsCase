//
//  NetworkManager.swift
//  NewsCase
//
//  Created by Missy on 24.12.2025.
//

import Foundation
import Moya

// MARK: - Protocol
protocol NetworkManagerProtocol {
    func fetchTopHeadlines(page: Int) async throws -> NewsResponse
    func searchNews(query: String, page: Int, date: String?, sortBy: String?) async throws -> NewsResponse
}

// MARK: - Class
final class NetworkManager {
    
    private let provider = MoyaProvider<APIService>()
    
    private func request<T: Decodable>(target: APIService) async throws -> T {
        return try await withCheckedThrowingContinuation { continuation in
            provider.request(target) { result in
                switch result {
                case .success(let response):
                    do {
                        let filteredResponse = try response.filterSuccessfulStatusCodes()
                        let data = try filteredResponse.map(T.self)
                        
                        continuation.resume(returning: data)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                    
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}

// MARK: - NetworkManagerProtocol
extension NetworkManager: NetworkManagerProtocol {
    func fetchTopHeadlines(page: Int) async throws -> NewsResponse {
        return try await request(target: .topHeadlines(page: page))
    }
    
    func searchNews(query: String, page: Int, date: String?, sortBy: String?) async throws -> NewsResponse {
        return try await request(target: .search(query: query, page: page, date: date, sortBy: sortBy))
    }
}
