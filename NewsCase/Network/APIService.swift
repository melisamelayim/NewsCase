//
//  APIService.swift
//  NewsCase
//
//  Created by Missy on 24.12.2025.
//

import Foundation
import Moya

// MARK: - API Enum
enum APIService {
    case topHeadlines(page: Int)
    case search(query: String, page: Int, date: String?, sortBy: String?)
}

// MARK: - TargetType Protocol
extension APIService: TargetType {
    var baseURL: URL {
        return URL(string: "https://newsapi.org/v2")!
    }
    
    var path: String {
        switch self {
        case .topHeadlines:
            return "/top-headlines"
        case .search:
            return "/everything"
        }
    }
    
    var method: Moya.Method {
        return .get
    }
    
    var task: Task {
        let apiKey = "7a97629d7dda4c2092b5f26c6c73ea4f"
        var params: [String: Any] = [
            "apiKey": apiKey,
            "pageSize": 20
        ]
        
        switch self {
        case .topHeadlines(let page):
            params["country"] = "us"
            params["page"] = page
            
        case .search(let query, let page, let date, let sortBy):
            params["q"] = query
            params["sortBy"] = "publishedAt"
            params["page"] = page
            
            if let sortBy = sortBy {
                params["sortBy"] = sortBy
            }
            
            if let date = date {
                params["from"] = date
                params["to"] = date
            }
        }
        return .requestParameters(parameters: params, encoding: URLEncoding.default)
    }
    
    var headers: [String: String]? {
        return ["Content-Type": "application/json"]
    }
}

// MARK: - Date Extension
extension Date {
    func toAPIString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: self)
    }
}
