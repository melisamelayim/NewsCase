//
//  FavoritesViewModel.swift
//  NewsCase
//
//  Created by Missy on 25.12.2025.
//

import Foundation

final class FavoritesViewModel {
    
    // MARK: - Properties
    private var allArticles: [Article] = []
    var currentArticles: [Article] = []
    var onReload: (() -> Void)?
    
    // MARK: - Core Data Methods
    func fetchFavorites() {
        let fetched = CoreDataManager.shared.fetchAllArticles()
        self.allArticles = fetched
        self.currentArticles = fetched
        
        onReload?()
    }
    
    func removeFavorite(article: Article) {
        guard let url = article.url else { return }
        
        CoreDataManager.shared.deleteArticle(url: url)
        fetchFavorites()
    }
    
    // MARK: - Logic
    func filterFavorites(query: String) {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            currentArticles = allArticles
            onReload?()
            return
        }
        
        currentArticles = allArticles.filter { article in
            let titleMatch = article.title?.localizedCaseInsensitiveContains(query) ?? false
            let descMatch = article.description?.localizedCaseInsensitiveContains(query) ?? false
            return titleMatch || descMatch
        }
        
        onReload?()
    }
    
    func sortFavorites(by option: String) {
        switch option {
        case "publishedAt":
            currentArticles.sort { ($0.publishedAt ?? "") > ($1.publishedAt ?? "") }
        case "popularity":
            currentArticles.sort { ($0.title ?? "") < ($1.title ?? "") }
        default:
            break
        }
        onReload?()
    }
}
