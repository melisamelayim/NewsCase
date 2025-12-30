//
//  NewsViewController.swift
//  NewsCase
//
//  Created by Missy on 23.12.2025.
//

import UIKit

final class NewsViewController: BaseViewController {
    
    // MARK: - Properties
    var viewModel: NewsViewModel?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBindings()
        viewModel?.loadTopHeadlines()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.delegate = self
    
        updateVisibleCellsFavoriteState()
    }
    
    // MARK: - Bindings
    private func setupBindings() {
        viewModel?.onStateChanged = { [weak self] state in
            DispatchQueue.main.async {
                guard let self = self else { return }
                
                switch state {
                case .loading:
                    if self.dataSource.snapshot().numberOfItems == 0 {
                        self.activityIndicator.startAnimating()
                    }
                    
                case .loaded:
                    self.activityIndicator.stopAnimating()
                    
                    if let articles = self.viewModel?.currentArticles {
                        self.updateSnapshot(with: articles)
                    }
                    
                case .error(let msg):
                    self.activityIndicator.stopAnimating()
                    let alert = UIAlertController(title: "Hata", message: msg, preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "Tamam", style: .default))
                    self.present(alert, animated: true)
                }
            }
        }
    }
    
    // MARK: - Overrides
    override func isArticleFavorite(_ article: Article) -> Bool {
        return viewModel?.isArticleFavorite(article) ?? false
    }
    
    override func toggleFavorite(for article: Article) {
        viewModel?.toggleFavorite(for: article)
    }
    
    override func handleFilter(option: String) {
        print("Filtre seçildi: \(option)")
        viewModel?.updateSortOption(option)
        
        if dataSource.snapshot().numberOfItems > 0 {
            collectionView.scrollToItem(at: IndexPath(item: 0, section: 0), at: .top, animated: true)
        }
    }
    
    override func handleDateFilter(date: Date) {
        print("Tarih seçildi: \(date)")
        viewModel?.filterByDate(date)
    }
    
    override func getCurrentDate() -> Date? {
        return viewModel?.selectedDate
    }
    
    override func handleSearch(query: String) {
        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            viewModel?.loadTopHeadlines()
        } else {
            viewModel?.searchNews(query: query)
        }
        
        if dataSource.snapshot().numberOfItems > 0 {
            collectionView.scrollToItem(at: IndexPath(item: 0, section: 0), at: .top, animated: true)
        }
    }
    
    override func makeSwipeActions(for indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        guard let article = dataSource.itemIdentifier(for: indexPath) else { return nil }
        
        let isFav = isArticleFavorite(article)
        
        let favoriteAction = UIContextualAction(style: .normal, title: nil) { [weak self] _, _, completion in
            self?.toggleFavorite(for: article)
            
            if let cell = self?.collectionView.cellForItem(at: indexPath) as? NewsCell {
                let newStatus = self?.isArticleFavorite(article) ?? false
                cell.setFavoriteState(isFavorite: newStatus)
            }
            
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            
            completion(true)
        }
        
        favoriteAction.image = UIImage(systemName: isFav ? "star.slash.fill" : "star.fill")
        favoriteAction.backgroundColor = isFav ? .systemGray : .systemYellow
        
        return UISwipeActionsConfiguration(actions: [favoriteAction])
    }
    
    // MARK: - Pagination
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let position = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let frameHeight = scrollView.frame.size.height
        
        if contentHeight < frameHeight { return }
        
        if position > (contentHeight - frameHeight - 100) {
            viewModel?.loadMore()
        }
    }
    
    // MARK: - Private favorite func
    private func updateVisibleCellsFavoriteState() {
        let visibleIndexPaths = collectionView.indexPathsForVisibleItems
        
        for indexPath in visibleIndexPaths {
            guard let article = dataSource.itemIdentifier(for: indexPath),
                  let cell = collectionView.cellForItem(at: indexPath) as? NewsCell else { continue }
            
            let isFav = viewModel?.isArticleFavorite(article) ?? false
            
            cell.setFavoriteState(isFavorite: isFav)
        }
    }
}
