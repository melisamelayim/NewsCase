//
//  Coordinator.swift
//  NewsCase
//
//  Created by Missy on 23.12.2025.
//

import UIKit

// MARK: - Protocol
protocol Coordinator: AnyObject {
    var childCoordinators: [Coordinator] { get set }
    var navigationController: UINavigationController { get set }
    
    func start()
}

// MARK: - Class
final class AppCoordinator {
    
    // MARK: - Properties
    var childCoordinators = [Coordinator]()
    var navigationController: UINavigationController
    let window: UIWindow?
    
    // MARK: - Init
    init(window: UIWindow?) {
        self.window = window
        self.navigationController = UINavigationController()
    }
}

// MARK: - Coordinator Protocol Conformance
extension AppCoordinator: Coordinator {
    func start() {
        let tabBarController = UITabBarController()
        
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .systemBackground
        
        tabBarController.tabBar.standardAppearance = appearance
        tabBarController.tabBar.scrollEdgeAppearance = appearance
        tabBarController.tabBar.tintColor = .systemBlue
        tabBarController.tabBar.unselectedItemTintColor = .systemGray
        
        let newsNavController = UINavigationController()
        let newsCoordinator = NewsCoordinator(navigationController: newsNavController)
        childCoordinators.append(newsCoordinator)
        newsCoordinator.start()
        
        let favoritesNavController = UINavigationController()
        let favoritesCoordinator = FavoritesCoordinator(navigationController: favoritesNavController)
        childCoordinators.append(favoritesCoordinator)
        favoritesCoordinator.start()
        
        tabBarController.viewControllers = [newsNavController, favoritesNavController]
        
        window?.rootViewController = tabBarController
        window?.makeKeyAndVisible()
    }
}

// MARK: - Coordinator Method
extension Coordinator {
    func goToDetail(article: Article) {
        let detailViewModel = DetailViewModel(article: article)
        
        let detailVC = DetailViewController()
        detailVC.viewModel = detailViewModel
        
        detailVC.hidesBottomBarWhenPushed = true
        
        navigationController.pushViewController(detailVC, animated: true)
    }
}
