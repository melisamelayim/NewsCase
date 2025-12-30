//
//  FilterPopoverViewController.swift
//  NewsCase
//
//  Created by Missy on 24.12.2025.
//

import UIKit

final class FilterPopupViewController: UIViewController {
    
    // MARK: - Properties
    var onFilterSelected: ((String) -> Void)?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    // MARK: - UI Elements
    private let containerStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .leading
        stack.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        stack.isLayoutMarginsRelativeArrangement = true
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private lazy var headerStack: UIStackView = {
        let icon = UIImageView(image: UIImage(systemName: "line.3.horizontal.decrease"))
        icon.tintColor = .label
        icon.contentMode = .scaleAspectFit
        icon.widthAnchor.constraint(equalToConstant: 16).isActive = true
        
        let label = UILabel()
        label.text = "Order by"
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .label
        
        let stack = UIStackView(arrangedSubviews: [icon, label])
        stack.axis = .horizontal
        stack.spacing = 8
        return stack
    }()
    
    private let separatorLine: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray5
        view.translatesAutoresizingMaskIntoConstraints = false
        view.heightAnchor.constraint(equalToConstant: 1).isActive = true
        return view
    }()
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        view.addSubview(containerStack)
        
        containerStack.addArrangedSubview(headerStack)
        containerStack.setCustomSpacing(16, after: headerStack)
        
        let popularityBtn = createOptionButton(title: "Popularity", key: "popularity")
        let publishedAtBtn = createOptionButton(title: "Publish at", key: "publishedAt")
        
        containerStack.addArrangedSubview(popularityBtn)
        containerStack.addArrangedSubview(publishedAtBtn)
        
        NSLayoutConstraint.activate([
            containerStack.topAnchor.constraint(equalTo: view.topAnchor),
            containerStack.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            containerStack.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            containerStack.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        preferredContentSize = CGSize(width: 160, height: 130)
    }
    
    // MARK: - Private Methods
    private func createOptionButton(title: String, key: String) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(title, for: .normal)
        btn.setTitleColor(.secondaryLabel, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
        btn.contentHorizontalAlignment = .left
        
        let action = UIAction { [weak self] _ in
            self?.onFilterSelected?(key)
            self?.dismiss(animated: true)
        }
        btn.addAction(action, for: .touchUpInside)
        
        return btn
    }
}
