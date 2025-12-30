//
//  CoreDataManager.swift
//  NewsCase
//
//  Created by Missy on 25.12.2025.
//

import UIKit
import CoreData

final class CoreDataManager {
   
    // MARK: - Properties
    static let shared = CoreDataManager()
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "NewsCase")
        container.loadPersistentStores { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Core Data could not be loaded: \(error), \(error.userInfo)")
            }
        }
        return container
    }()
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    private init() {}
    
    // MARK: - Data Methods
    func saveArticle(_ article: Article) {
        if isFavorite(url: article.url) { return }
        
        let entity = ArticleEntity(context: context)
        
        entity.title = article.title
        entity.desc = article.description
        entity.author = article.author
        entity.publishedAt = article.publishedAt
        entity.url = article.url
        entity.urlToImage = article.urlToImage
        entity.sourceName = article.source?.name
        
        saveContext()
    }
    
    func deleteArticle(url: String) {
        let fetchRequest: NSFetchRequest<ArticleEntity> = ArticleEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "url == %@", url)
        
        do {
            let results = try context.fetch(fetchRequest)
            if let objectToDelete = results.first {
                context.delete(objectToDelete)
                saveContext()
            }
        } catch {
            return
        }
    }
    
    // MARK: - Fetch Methods
    func fetchAllArticles() -> [Article] {
        let fetchRequest: NSFetchRequest<ArticleEntity> = ArticleEntity.fetchRequest()
        
        do {
            let resultEntities = try context.fetch(fetchRequest)
            
            let articles = resultEntities.map { entity in
                return Article(
                    source: Source(id: nil, name: entity.sourceName),
                    author: entity.author,
                    title: entity.title,
                    description: entity.desc,
                    url: entity.url,
                    urlToImage: entity.urlToImage,
                    publishedAt: entity.publishedAt,
                    content: nil
                )
            }
            return articles.reversed()
        } catch {
            return []
        }
    }
    
    func isFavorite(url: String?) -> Bool {
        guard let url = url else { return false }
        let fetchRequest: NSFetchRequest<ArticleEntity> = ArticleEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "url == %@", url)
        
        do {
            let count = try context.count(for: fetchRequest)
            return count > 0
        } catch {
            return false
        }
    }
    
    // MARK: - Private Methods
    private func saveContext() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
            }
        }
    }
}
