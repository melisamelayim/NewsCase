//
//  NewsCell.swift
//  NewsCase
//
//  Created by Missy on 23.12.2025.
//

import UIKit
import Kingfisher

final class NewsCell: UICollectionViewCell {
    
    // MARK: - Properties
    static let identifier = "NewsCell"
    var onFavoriteTapped: (() -> Void)?
    private var isFavorite: Bool = false
    
    // MARK: - UI Elements
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray6
        view.layer.cornerRadius = 12
        view.clipsToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let newsImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 4
        iv.backgroundColor = .systemGray3
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        label.numberOfLines = 1
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 13, weight: .regular)
        label.numberOfLines = 2
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    lazy var favoriteButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
        btn.setImage(UIImage(systemName: "star", withConfiguration: config), for: .normal)
        btn.tintColor = .systemGray3
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.addTarget(self, action: #selector(handleFavoriteTap), for: .touchUpInside)
        return btn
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
    
    // MARK: - Lifecycle
    override func prepareForReuse() {
        super.prepareForReuse()
        newsImageView.image = nil
        titleLabel.text = nil
        descriptionLabel.text = nil
        
        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
        favoriteButton.setImage(UIImage(systemName: "star", withConfiguration: config), for: .normal)
        favoriteButton.tintColor = .systemGray4
        
        isFavorite = false
        setFavoriteState(isFavorite: false)
    }
    
    // MARK: - Setup
    private func setupUI() {
        contentView.backgroundColor = .clear
        backgroundColor = .clear
        
        contentView.addSubview(containerView)
        containerView.addSubview(newsImageView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(descriptionLabel)
        containerView.addSubview(favoriteButton)
    }
    
    private func setupConstraints() {
        let padding: CGFloat = 12
        let imageSize: CGFloat = 50
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            containerView.heightAnchor.constraint(equalToConstant: 80),
            
            newsImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: padding),
            newsImageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            newsImageView.widthAnchor.constraint(equalToConstant: imageSize),
            newsImageView.heightAnchor.constraint(equalToConstant: imageSize),
            
            favoriteButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -padding),
            favoriteButton.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            favoriteButton.widthAnchor.constraint(equalToConstant: 24),
            favoriteButton.heightAnchor.constraint(equalToConstant: 24),
            
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: padding),
            titleLabel.leadingAnchor.constraint(equalTo: newsImageView.trailingAnchor, constant: padding),
            titleLabel.trailingAnchor.constraint(equalTo: favoriteButton.leadingAnchor, constant: -padding),
            
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            descriptionLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            descriptionLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor)
        ])
    }
    
    // MARK: - Configuration
    func configure(with article: Article) {
        titleLabel.text = article.title
        descriptionLabel.text = article.description
        
        if let urlString = article.urlToImage, let url = URL(string: urlString) {
            newsImageView.kf.setImage(with: url, options: [.transition(.fade(0.3))])
        }
    }
    
    func setFavoriteState(isFavorite: Bool) {
        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
        let imageName = isFavorite ? "star.fill" : "star"
        let color = isFavorite ? UIColor.systemYellow : UIColor.secondaryLabel
        
        favoriteButton.setImage(UIImage(systemName: imageName, withConfiguration: config), for: .normal)
        favoriteButton.tintColor = color
    }
    
    // MARK: - Actions
    @objc private func handleFavoriteTap() {
        isFavorite.toggle()
        setFavoriteState(isFavorite: isFavorite)
        onFavoriteTapped?()
    }
}
