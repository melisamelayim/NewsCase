//
//  NewsSearchView.swift
//  NewsCase
//
//  Created by Missy on 23.12.2025.
//

import UIKit

// MARK: - Protocol
protocol NewsSearchViewDelegate: AnyObject {
    func didSearch(query: String)
    func didTapFilter(sender: UIButton)
    func didTapCalendar(sender: UIButton)
}

final class NewsSearchView: UIView {
    
    // MARK: - Properties
    weak var delegate: NewsSearchViewDelegate?
    private var searchTimer: Timer?
    
    // MARK: - UI Elements
    private let mainStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 12
        stack.alignment = .center
        stack.distribution = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let searchContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray6
        view.layer.cornerRadius = 16
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let searchContentStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let searchIcon: UIImageView = {
        let image = UIImageView(image: UIImage(systemName: "magnifyingglass"))
        image.tintColor = .secondaryLabel
        image.contentMode = .scaleAspectFit
        image.translatesAutoresizingMaskIntoConstraints = false
        return image
    }()
    
    private lazy var searchTextField: UITextField = {
        let textF = UITextField()
        textF.placeholder = "Search"
        textF.borderStyle = .none
        textF.returnKeyType = .search
        textF.delegate = self
        textF.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        return textF
    }()
    
    private lazy var calendarButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
        button.setImage(UIImage(systemName: "calendar", withConfiguration: config), for: .normal)
        button.tintColor = .secondaryLabel
        button.addTarget(self, action: #selector(handleCalendarTap), for: .touchUpInside)
        return button
    }()
    
    private lazy var filterButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 12, weight: .bold)
        button.setImage(UIImage(systemName: "line.3.horizontal.decrease", withConfiguration: config), for: .normal)
        button.tintColor = .systemBackground
        button.backgroundColor = .label
        button.layer.cornerRadius = 16
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(handleFilterTap), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    private func setupUI() {
        backgroundColor = .clear
        
        addSubview(mainStackView)
        
        searchContainerView.addSubview(searchContentStack)
        searchContentStack.addArrangedSubview(searchIcon)
        searchContentStack.addArrangedSubview(searchTextField)
        searchContentStack.addArrangedSubview(calendarButton)
        
        mainStackView.addArrangedSubview(searchContainerView)
        mainStackView.addArrangedSubview(filterButton)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            mainStackView.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            mainStackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            mainStackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            mainStackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4),
            
            filterButton.widthAnchor.constraint(equalToConstant: 32),
            filterButton.heightAnchor.constraint(equalToConstant: 32),
            
            searchContainerView.heightAnchor.constraint(equalToConstant: 32),
            
            searchContentStack.leadingAnchor.constraint(equalTo: searchContainerView.leadingAnchor, constant: 12),
            searchContentStack.trailingAnchor.constraint(equalTo: searchContainerView.trailingAnchor, constant: -12),
            searchContentStack.centerYAnchor.constraint(equalTo: searchContainerView.centerYAnchor),
            
            searchIcon.widthAnchor.constraint(equalToConstant: 20),
            searchIcon.heightAnchor.constraint(equalToConstant: 20),
            
            calendarButton.widthAnchor.constraint(equalToConstant: 24),
            calendarButton.heightAnchor.constraint(equalToConstant: 24),
        ])
    }
    
    // MARK: - Actions
    @objc private func handleFilterTap() {
        delegate?.didTapFilter(sender: filterButton)
    }
    
    @objc private func handleCalendarTap() {
        delegate?.didTapCalendar(sender: calendarButton)
    }
    
    @objc private func textFieldDidChange(_ textField: UITextField) {
        searchTimer?.invalidate()
        searchTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: false, block: { [weak self] _ in
            guard let self = self, let text = textField.text else { return }
            self.delegate?.didSearch(query: text)
        })
    }
}

// MARK: - TextField Delegate
extension NewsSearchView: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
