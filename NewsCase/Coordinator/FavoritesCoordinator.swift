//
//  FavoritesCoordinator.swift
//  NewsCase
//
//  Created by Missy on 24.12.2025.
//

import UIKit

final class FavoritesCoordinator: Coordinator {
    // MARK: - Properties
    var childCoordinators = [Coordinator]()
    var navigationController: UINavigationController
    
    // MARK: - Init
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    // MARK: - Start Method
    func start() {
        let viewController = FavoritesViewController()
        
        viewController.title = "Favorites"
        navigationController.tabBarItem = UITabBarItem(title: nil, image: UIImage(systemName: "bookmark"), tag: 1)
        
        viewController.onNewsSelect = { [weak self] article in
            self?.goToDetail(article: article)
        }
        
        navigationController.pushViewController(viewController, animated: false)
    }
}
