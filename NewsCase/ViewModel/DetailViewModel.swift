//
//  DetailViewModel.swift
//  NewsCase
//
//  Created by Missy on 24.12.2025.
//

import Foundation

final class DetailViewModel {
    
    // MARK: - Properties
    private let article: Article
    
    var title: String {
        return article.title ?? ""
    }
    
    var author: String {
        return "Author: \(article.author ?? "Unknown")"
    }
    
    var date: String {
        return "Published On: \(article.publishedAt?.prefix(10) ?? "")"
    }
    
    var description: String {
        return article.description ?? article.content ?? "No description available."
    }
    
    var imageUrl: URL? {
        guard let string = article.urlToImage else { return nil }
        return URL(string: string)
    }
    
    var sourceUrl: URL? {
        guard let string = article.url else { return nil }
        return URL(string: string)
    }
    
    // MARK: - Init
    init(article: Article) {
        self.article = article
    }
    
    // MARK: - Methods
    func isFavorite() -> Bool {
        return CoreDataManager.shared.isFavorite(url: article.url)
    }
    
    func toggleFavorite() {
        if isFavorite() {
            if let url = article.url {
                CoreDataManager.shared.deleteArticle(url: url)
            }
        } else {
            CoreDataManager.shared.saveArticle(article)
        }
    }
}
