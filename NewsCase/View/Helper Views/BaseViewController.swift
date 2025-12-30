//
//  BaseViewController.swift
//  NewsCase
//
//  Created by Missy on 23.12.2025.
//

import UIKit

class BaseViewController: UIViewController {

    // MARK: - Properties
    enum Section { case main }
    var dataSource: UICollectionViewDiffableDataSource<Section, Article>!
    var onNewsSelect: ((Article) -> Void)?
    
    // MARK: - UI Components
    lazy var headerView: NewsSearchView = {
        let view = NewsSearchView()
        view.delegate = self
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    lazy var collectionView: UICollectionView = {
        var config = UICollectionLayoutListConfiguration(appearance: .plain)
        config.backgroundColor = .systemBackground
        config.showsSeparators = false
        config.trailingSwipeActionsConfigurationProvider = { [weak self] indexPath in
            return self?.makeSwipeActions(for: indexPath)
        }
        
        let layout = UICollectionViewCompositionalLayout.list(using: config)
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.keyboardDismissMode = .onDrag
        cv.delegate = self
        cv.translatesAutoresizingMaskIntoConstraints = false
        
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        cv.refreshControl = refreshControl
        
        return cv
    }()
    
    let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "No news found."
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBaseUI()
        configureDataSource()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.delegate = self
    }
    
    // MARK: - UI Setup
    private func setupBaseUI() {
        view.backgroundColor = .systemBackground
        view.addSubview(headerView)
        view.addSubview(collectionView)
        view.addSubview(activityIndicator)
        view.addSubview(emptyStateLabel)
        
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 60),
            
            collectionView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    // MARK: - Logic
    func configureDataSource() {
        let cellRegistration = UICollectionView.CellRegistration<NewsCell, Article> { [weak self] cell, indexPath, article in
            cell.configure(with: article)
            let isFav = self?.isArticleFavorite(article) ?? false
            cell.setFavoriteState(isFavorite: isFav)
            
            cell.onFavoriteTapped = {
                self?.toggleFavorite(for: article)
                let newStatus = self?.isArticleFavorite(article) ?? false
                cell.setFavoriteState(isFavorite: newStatus)
            }
        }
        
        dataSource = UICollectionViewDiffableDataSource<Section, Article>(collectionView: collectionView) { (cv, indexPath, article) in
            return cv.dequeueConfiguredReusableCell(using: cellRegistration, for: indexPath, item: article)
        }
    }
    
    func updateSnapshot(with articles: [Article], animate: Bool = true) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, Article>()
        snapshot.appendSections([.main])
        snapshot.appendItems(articles)
        
        emptyStateLabel.isHidden = !articles.isEmpty
        collectionView.isHidden = articles.isEmpty
        
        dataSource.apply(snapshot, animatingDifferences: animate)
        collectionView.refreshControl?.endRefreshing()
    }
    
    func showError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    // MARK: - Popups
    func showFilterOptions(sender: UIButton) {
        let filterVC = FilterPopupViewController()
        filterVC.onFilterSelected = { [weak self] sortKey in
            self?.handleFilter(option: sortKey)
        }
        filterVC.modalPresentationStyle = .popover
        if let popover = filterVC.popoverPresentationController {
            popover.delegate = self
            popover.sourceView = sender
            popover.sourceRect = sender.bounds
        }
        present(filterVC, animated: true)
    }
    
    func showDatePicker(sender: UIButton) {
        let calendarVC = CalendarPopupViewController(selectedDate: getCurrentDate())
        calendarVC.onDateSelected = { [weak self] date in
            self?.handleDateFilter(date: date)
            calendarVC.dismiss(animated: true)
        }
        calendarVC.modalPresentationStyle = .popover
        if let popover = calendarVC.popoverPresentationController {
            popover.delegate = self
            popover.sourceView = sender
            popover.sourceRect = sender.bounds
        }
        present(calendarVC, animated: true)
    }
    
    // MARK: - Actions & Overrides
    @objc func handleRefresh() { }
    func isArticleFavorite(_ article: Article) -> Bool { return false }
    func toggleFavorite(for article: Article) { }
    func makeSwipeActions(for indexPath: IndexPath) -> UISwipeActionsConfiguration? { return nil }
    func handleSearch(query: String) { }
    func handleFilter(option: String) { }
    func handleDateFilter(date: Date) { }
    func getCurrentDate() -> Date? { return nil }
}

// MARK: - Delegates
extension BaseViewController: NewsSearchViewDelegate {
    func didSearch(query: String) { handleSearch(query: query) }
    func didTapFilter(sender: UIButton) { showFilterOptions(sender: sender) }
    func didTapCalendar(sender: UIButton) { showDatePicker(sender: sender) }
}

extension BaseViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let article = dataSource.itemIdentifier(for: indexPath) else { return }
        onNewsSelect?(article)
    }
}

extension BaseViewController: UIPopoverPresentationControllerDelegate {
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
        return .none
    }
}

extension BaseViewController: ImageAnimationProtocol, UINavigationControllerDelegate {
    var zoomImageView: UIImageView? {
        guard let indexPath = collectionView.indexPathsForSelectedItems?.first,
              let cell = collectionView.cellForItem(at: indexPath) as? NewsCell else { return nil }
        return cell.newsImageView
    }
    
    func navigationController(_ navigationController: UINavigationController, animationControllerFor operation: UINavigationController.Operation, from fromVC: UIViewController, to toVC: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        if fromVC is BaseViewController && toVC is DetailViewController {
            return ImageAnimation(operation: operation)
        } else if fromVC is DetailViewController && toVC is BaseViewController {
            return ImageAnimation(operation: operation)
        }
        return nil
    }
}
