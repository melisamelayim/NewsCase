//
//  DetailViewController.swift
//  NewsCase
//
//  Created by Missy on 25.12.2025.
//

import UIKit
import WebKit
import Kingfisher

final class DetailViewController: UIViewController {
    
    // MARK: - Properties
    var viewModel: DetailViewModel!
    
    // MARK: - UI Elements
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.numberOfLines = 0
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let authorLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let dateLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var customSegmentView: CustomSegmentedControl = {
        let view = CustomSegmentedControl(items: ["Description", "Source"])
        view.translatesAutoresizingMaskIntoConstraints = false
        
        view.onIndexChanged = { [weak self] index in
            self?.handleSegmentChange(index: index)
        }
        return view
    }()
    
    private let scrollView: UIScrollView = {
        let scroll = UIScrollView()
        scroll.isHidden = false
        scroll.translatesAutoresizingMaskIntoConstraints = false
        return scroll
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    fileprivate let articleImageView: UIImageView = {
        let image = UIImageView()
        image.contentMode = .scaleAspectFill
        image.clipsToBounds = true
        image.layer.cornerRadius = 6
        image.backgroundColor = .systemGray4
        image.translatesAutoresizingMaskIntoConstraints = false
        return image
    }()
    
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let webView: WKWebView = {
        let web = WKWebView()
        web.isHidden = true
        web.layer.cornerRadius = 12
        web.clipsToBounds = true
        web.translatesAutoresizingMaskIntoConstraints = false
        return web
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        configure()
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        let favoriteBtn = UIBarButtonItem(
            image: UIImage(systemName: "star"),
            style: .plain,
            target: self,
            action: #selector(handleDetailFavorite)
        )
        
        navigationItem.rightBarButtonItem = favoriteBtn
        updateFavoriteIcon()
        
        view.addSubview(titleLabel)
        view.addSubview(authorLabel)
        view.addSubview(dateLabel)
        view.addSubview(customSegmentView)
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(articleImageView)
        contentView.addSubview(descriptionLabel)
        
        view.addSubview(webView)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        let padding: CGFloat = 20
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: padding),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -padding),
            
            authorLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            authorLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            
            dateLabel.topAnchor.constraint(equalTo: authorLabel.bottomAnchor, constant: 4),
            dateLabel.leadingAnchor.constraint(equalTo: authorLabel.leadingAnchor),
            
            customSegmentView.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 20),
            customSegmentView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            customSegmentView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            customSegmentView.heightAnchor.constraint(equalToConstant: 45),
            
            scrollView.topAnchor.constraint(equalTo: customSegmentView.bottomAnchor, constant: 20),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            articleImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            articleImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: padding),
            articleImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -padding),
            articleImageView.heightAnchor.constraint(equalToConstant: 250),
            
            descriptionLabel.topAnchor.constraint(equalTo: articleImageView.bottomAnchor, constant: 16),
            descriptionLabel.leadingAnchor.constraint(equalTo: articleImageView.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: articleImageView.trailingAnchor),
            descriptionLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20),
            
            webView.topAnchor.constraint(equalTo: customSegmentView.bottomAnchor, constant: 20),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    // MARK: - Configuration
    private func configure() {
        titleLabel.text = viewModel.title
        authorLabel.text = viewModel.author
        dateLabel.text = viewModel.date
        descriptionLabel.text = viewModel.description
        
        if let url = viewModel.imageUrl {
            articleImageView.kf.setImage(with: url)
        }
        
        if let sourceUrl = viewModel.sourceUrl {
            let request = URLRequest(url: sourceUrl)
            webView.load(request)
        }
    }
    
    private func updateFavoriteIcon() {
        let isFav = viewModel.isFavorite()
        let imageName = isFav ? "star.fill" : "star"
        navigationItem.rightBarButtonItem?.image = UIImage(systemName: imageName)
        navigationItem.rightBarButtonItem?.tintColor = isFav ? .systemYellow : .systemGray
    }
    
    // MARK: - Actions
    private func handleSegmentChange(index: Int) {
        UIView.animate(withDuration: 0.3) {
            if index == 0 {
                self.scrollView.isHidden = false
                self.scrollView.alpha = 1
                self.webView.isHidden = true
                self.webView.alpha = 0
            } else {
                self.scrollView.isHidden = true
                self.scrollView.alpha = 0
                self.webView.isHidden = false
                self.webView.alpha = 1
            }
        }
    }
    
    @objc private func handleDetailFavorite() {
        viewModel.toggleFavorite()
        updateFavoriteIcon()
    }
}

// MARK: - Image Animation Protocol
extension DetailViewController: ImageAnimationProtocol {
    var zoomImageView: UIImageView? {
        return self.articleImageView
    }
}

// MARK: - Custom Segmented Control
final class CustomSegmentedControl: UIView {
    
    // MARK: - Properties
    var onIndexChanged: ((Int) -> Void)?
    private var buttons: [UIButton] = []
    private var selectorViewLeadingConstraint: NSLayoutConstraint?
    
    // MARK: - UI Elements
    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let bottomLineView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray4
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let selectorView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBlue
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // MARK: - Init
    init(items: [String]) {
        super.init(frame: .zero)
        setupBottom(items: items)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    private func setupBottom(items: [String]) {
        addSubview(bottomLineView)
        addSubview(selectorView)
        addSubview(stackView)
        
        for (index, title) in items.enumerated() {
            let button = UIButton(type: .system)
            button.setTitle(title, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
            button.tag = index
            button.addTarget(self, action: #selector(buttonTapped(_:)), for: .touchUpInside)
            
            if index == 0 {
                button.setTitleColor(.label, for: .normal)
            } else {
                button.setTitleColor(.systemGray, for: .normal)
            }
            
            stackView.addArrangedSubview(button)
            buttons.append(button)
        }
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -2),
            
            bottomLineView.bottomAnchor.constraint(equalTo: bottomAnchor),
            bottomLineView.leadingAnchor.constraint(equalTo: leadingAnchor),
            bottomLineView.trailingAnchor.constraint(equalTo: trailingAnchor),
            bottomLineView.heightAnchor.constraint(equalToConstant: 4),
            
            selectorView.bottomAnchor.constraint(equalTo: bottomAnchor),
            selectorView.heightAnchor.constraint(equalToConstant: 4),
            selectorView.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 1 / CGFloat(items.count))
        ])
        
        selectorViewLeadingConstraint = selectorView.leadingAnchor.constraint(equalTo: leadingAnchor)
        selectorViewLeadingConstraint?.isActive = true
    }
    
    // MARK: - Actions
    @objc private func buttonTapped(_ sender: UIButton) {
        let index = sender.tag
        
        for (indx, button) in buttons.enumerated() {
            button.setTitleColor(indx == index ? .label : .systemGray, for: .normal)
        }
        
        let segmentWidth = frame.width / CGFloat(buttons.count)
        selectorViewLeadingConstraint?.constant = segmentWidth * CGFloat(index)
        
        UIView.animate(withDuration: 0.3) {
            self.layoutIfNeeded()
        }
        
        onIndexChanged?(index)
    }
}
