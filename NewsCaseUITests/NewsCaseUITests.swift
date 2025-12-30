//
//  NewsCaseUITests.swift
//  NewsCaseUITests
//
//  Created by Missy on 25.12.2025.
//

import XCTest

final class NewsCaseUITests: XCTestCase {
    let app = XCUIApplication()
    
    override func setUp() {
        continueAfterFailure = false
        app.launch()
    }
    
    func test_SearchFunctionality() {
        let searchField = app.textFields["Search"]
        XCTAssertTrue(searchField.exists)
        
        searchField.tap()
        searchField.typeText("Tesla")
        
        let firstCell = app.collectionViews.cells.firstMatch
        XCTAssertTrue(firstCell.waitForExistence(timeout: 10))
    }
    
    func test_TabBarNavigation() {
        let tabBar = app.tabBars.firstMatch
        let favoritesTab = tabBar.buttons.element(boundBy: 1)
        
        XCTAssertTrue(favoritesTab.exists)
        favoritesTab.tap()
        
        let navTitle = app.navigationBars["Favorites"]
        XCTAssertTrue(navTitle.waitForExistence(timeout: 5))
    }
    
    func test_FavoriteState_BetweenDetailAndHome() {
        let firstCell = app.collectionViews.cells.firstMatch
        XCTAssertTrue(firstCell.waitForExistence(timeout: 10))
        
        firstCell.tap()
        
        let favoriteButton = app.navigationBars.buttons["star"]
        let favoriteButtonSelected = app.navigationBars.buttons["star.fill"]
        
        if favoriteButton.exists {
            favoriteButton.tap()
        } else if favoriteButtonSelected.exists {
            favoriteButtonSelected.tap()
        }
        
        app.navigationBars.buttons.element(boundBy: 0).tap()
        
        XCTAssertTrue(firstCell.exists)
    }
}
