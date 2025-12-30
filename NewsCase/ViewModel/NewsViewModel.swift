//
//  NewsViewModel.swift
//  NewsCase
//
//  Created by Missy on 24.12.2025.
//

import Foundation

// MARK: - Enums
enum LoadingState {
    case loading
    case loaded
    case error(String)
}

final class NewsViewModel {
    
    // MARK: - Properties
    var onStateChanged: ((LoadingState) -> Void)?
    public private(set) var selectedDate: Date?
    
    var currentArticles: [Article] {
        return articles
    }
    
    var numberOfItems: Int {
        articles.count
    }
    
    private let service: NetworkManagerProtocol
    private var articles: [Article] = []
    
    private var currentPage = 1
    private var totalResults = 0
    private var isFetching = false
    private var currentQuery: String?
    private var currentSort: String = "publishedAt"
    
    // MARK: - Init
    init(service: NetworkManagerProtocol) {
        self.service = service
    }
    
    // MARK: - Data Loading Methods
    func loadTopHeadlines() {
        resetPagination()
        fetchData(query: nil)
    }
    
    func searchNews(query: String) {
        guard !query.isEmpty else { return }
        
        resetPagination()
        currentQuery = query
        fetchData(query: query)
    }
    
    func loadMore() {
        guard !isFetching, articles.count < totalResults else { return }
        
        if currentPage >= 5 {
            return
        }
        fetchData(query: currentQuery)
    }
    
    func updateSortOption(_ sortOption: String) {
        guard currentSort != sortOption else { return }
        
        self.currentSort = sortOption
        resetPagination()
        
        let searchQuery = (currentQuery == nil || currentQuery!.isEmpty) ? "general" : currentQuery!
        fetchData(query: searchQuery)
    }
    
    func filterByDate(_ date: Date) {
        self.selectedDate = date
        resetPagination()
        
        let searchQuery = (currentQuery == nil || currentQuery!.isEmpty) ? "general" : currentQuery!
        
        fetchData(query: searchQuery)
    }
    
    // MARK: - Helper Methods
    func article(at index: Int) -> Article? {
        guard index < articles.count else { return nil }
        return articles[index]
    }
    
    func isArticleFavorite(_ article: Article) -> Bool {
        return CoreDataManager.shared.isFavorite(url: article.url)
    }
    
    func toggleFavorite(for article: Article) {
        if isArticleFavorite(article) {
            if let url = article.url {
                CoreDataManager.shared.deleteArticle(url: url)
            }
        } else {
            CoreDataManager.shared.saveArticle(article)
        }
    }
    
    // MARK: - Private Methods
    private func resetPagination() {
        articles = []
        currentPage = 1
        totalResults = 0
        currentQuery = nil
        onStateChanged?(.loading)
    }
    
    private func fetchData(query: String?) {
        guard !isFetching else { return }
        isFetching = true
        
        Task {
            do {
                let response: NewsResponse
                if let query = query {
                    let dateString = selectedDate?.toAPIString()
                    response = try await service.searchNews(query: query, page: currentPage, date: dateString, sortBy: currentSort)
                } else {
                    response = try await service.fetchTopHeadlines(page: currentPage)
                }
                
                if currentPage == 1 {
                    self.articles = response.articles
                } else {
                    self.articles.append(contentsOf: response.articles)
                }
                
                self.totalResults = response.totalResults
                self.currentPage += 1
                self.isFetching = false
                
                onStateChanged?(.loaded)
                
            } catch {
                self.isFetching = false
                onStateChanged?(.error(error.localizedDescription))
            }
        }
    }
}
