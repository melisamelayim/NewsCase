//
//  NewsCoordinator.swift
//  NewsCase
//
//  Created by Missy on 23.12.2025.
//

import UIKit

final class NewsCoordinator: Coordinator {
    // MARK: - Properties
    var childCoordinators = [Coordinator]()
    var navigationController: UINavigationController
    
    // MARK: - Init
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    // MARK: - Start Method
    func start() {
        let service = NetworkManager()
        let viewModel = NewsViewModel(service: service)
        let viewController = NewsViewController()
        viewController.viewModel = viewModel
        
        viewController.title = "News"
        navigationController.tabBarItem = UITabBarItem(title: nil, image: UIImage(systemName: "house"), tag: 0)
        
        viewController.onNewsSelect = { [weak self] article in
            self?.goToDetail(article: article)
        }
        
        navigationController.pushViewController(viewController, animated: false)
    }
}
