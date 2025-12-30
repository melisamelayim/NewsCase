//
//  FavoritesViewController.swift
//  NewsCase
//
//  Created by Missy on 25.12.2025.
//

import UIKit

final class FavoritesViewController: BaseViewController {
    
    // MARK: - Properties
    private let viewModel = FavoritesViewModel()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Favorites"
        
        viewModel.onReload = { [weak self] in
            guard let self = self else { return }
            self.updateSnapshot(with: self.viewModel.currentArticles)
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        viewModel.fetchFavorites()
    }
    
    // MARK: - Overrides
    override func handleSearch(query: String) {
        viewModel.filterFavorites(query: query)
    }
    
    override func toggleFavorite(for article: Article) {
        viewModel.removeFavorite(article: article)
    }
    
    override func isArticleFavorite(_ article: Article) -> Bool {
        return true
    }
    
    override func handleFilter(option: String) {
        viewModel.sortFavorites(by: option)
    }
    
    override func makeSwipeActions(for indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .destructive, title: "Remove") { [weak self] _, _, completion in
            if let article = self?.dataSource.itemIdentifier(for: indexPath) {
                self?.viewModel.removeFavorite(article: article)
            }
            completion(true)
        }
        delete.image = UIImage(systemName: "trash")
        return UISwipeActionsConfiguration(actions: [delete])
    }
}
