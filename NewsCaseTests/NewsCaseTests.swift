//
//  NewsCaseTests.swift
//  NewsCaseTests
//
//  Created by Missy on 25.12.2025.
//

import XCTest
@testable import NewsCase

final class NewsCaseTests: XCTestCase {
    
    func test_NewsViewModel_WhenLoadTopHeadlines_ShouldUpdateArticles() async {
        let mockService = MockNetworkManager()
        let sut = NewsViewModel(service: mockService)
        let mockArticle = Article(
            source: nil,
            author: "Test",
            title: "Test Title",
            description: nil,
            url: "test.com",
            urlToImage: nil,
            publishedAt: nil,
            content: nil
        )
        
        mockService.mockResponse = NewsResponse(
            status: "ok",
            totalResults: 1,
            articles: [mockArticle]
        )
        
        sut.loadTopHeadlines()
        
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        XCTAssertTrue(mockService.isFetchCalled)
        XCTAssertEqual(sut.numberOfItems, 1)
        XCTAssertEqual(sut.article(at: 0)?.title, "Test Title")
    }
    
    func test_CoreDataManager_SaveArticle_ShouldExistInFavorites() {
        let manager = CoreDataManager.shared
        let article = Article(
            source: nil,
            author: nil,
            title: "Save Test",
            description: nil,
            url: "savetest.com",
            urlToImage: nil,
            publishedAt: nil,
            content: nil
        )
        
        manager.saveArticle(article)
        
        XCTAssertTrue(manager.isFavorite(url: "savetest.com"))
        
        manager.deleteArticle(url: "savetest.com")
    }
    
    func test_ArticleModel_Equality_ShouldDependOnID() {
        let article1 = Article(
            source: nil,
            author: nil,
            title: "T1",
            description: nil,
            url: "u1",
            urlToImage: nil,
            publishedAt: nil,
            content: nil
        )
        var article2 = article1
        article2.id = UUID()
        
        XCTAssertNotEqual(article1, article2)
    }
}
