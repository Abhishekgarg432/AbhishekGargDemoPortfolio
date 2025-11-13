//
//  HoldingsViewModelTests.swift
//  AbhishekGargDemoTests
//
//  Created by Abhishek Garg on 11/13/25.
//

import XCTest
@testable import AbhishekGargDemo

final class HoldingsViewModelTests: XCTestCase {
    
    var viewModel: HoldingsViewModel!
    var mockRepository: MockHoldingsRepository!
    var mockDelegate: MockHoldingsViewModelDelegate!
    
    override func setUp() {
        super.setUp()
        mockRepository = MockHoldingsRepository()
        mockDelegate = MockHoldingsViewModelDelegate()
        viewModel = HoldingsViewModel(repository: mockRepository)
        viewModel.delegate = mockDelegate
    }
    
    override func tearDown() {
        viewModel = nil
        mockRepository = nil
        mockDelegate = nil
        super.tearDown()
    }

    // MARK: - Computed Properties Tests
    func testTotalInvestment_WithEmptyHoldings() {
        XCTAssertEqual(viewModel.totalInvestment, 0.0)
    }
    
    func testTotalInvestment_WithHoldings() {
        let holdings = createSampleHoldings()
        viewModel.holdings = holdings
        
        // Expected: (35 * 990) + (118.25 * 100) = 34650 + 11825 = 46475
        let expected = (35.0 * 990.0) + (118.25 * 100.0)
        XCTAssertEqual(viewModel.totalInvestment, expected, accuracy: 0.01)
    }
    
    func testCurrentValue_WithHoldings() {
        let holdings = createSampleHoldings()
        viewModel.holdings = holdings
        
        // Expected: (38.05 * 990) + (118.25 * 100) = 37669.5 + 11825 = 49494.5
        let expected = (38.05 * 990.0) + (118.25 * 100.0)
        XCTAssertEqual(viewModel.currentValue, expected, accuracy: 0.01)
    }
    
    func testTotalPnL_WithHoldings() {
        let holdings = createSampleHoldings()
        viewModel.holdings = holdings
        
        let expectedTotalInvestment = (35.0 * 990.0) + (118.25 * 100.0)
        let expectedCurrentValue = (38.05 * 990.0) + (118.25 * 100.0)
        let expectedPnL = expectedCurrentValue - expectedTotalInvestment
        
        XCTAssertEqual(viewModel.totalPnL, expectedPnL, accuracy: 0.01)
    }
    
    func testTodaysPnL_WithHoldings() {
        let holdings = createSampleHoldings()
        viewModel.holdings = holdings
        
        // Today's P&L = (Close - LTP) * Quantity
        // Holding 1: (40 - 38.05) * 990 = 1930.5
        // Holding 2: (118.25 - 118.25) * 100 = 0
        // Total: 1930.5
        let expected = (40.0 - 38.05) * 990.0 + (118.25 - 118.25) * 100.0
        XCTAssertEqual(viewModel.todaysPnL, expected, accuracy: 0.01)
    }
    
    // MARK: - Edge Cases
    
    func testCalculations_WithZeroQuantity() {
        let holdings = [
            Holding(symbol: "TEST", quantity: 0, ltp: 100, avgPrice: 50, close: 110)
        ]
        viewModel.holdings = holdings
        
        XCTAssertEqual(viewModel.totalInvestment, 0.0)
        XCTAssertEqual(viewModel.currentValue, 0.0)
        XCTAssertEqual(viewModel.totalPnL, 0.0)
        XCTAssertEqual(viewModel.todaysPnL, 0.0)
    }
    
    func testCalculations_WithNegativeValues() {
        let holdings = [
            Holding(symbol: "TEST", quantity: 10, ltp: -10, avgPrice: 20, close: -5)
        ]
        viewModel.holdings = holdings
        
        // Should handle negative values correctly
        XCTAssertEqual(viewModel.totalInvestment, 200.0)
        XCTAssertEqual(viewModel.currentValue, -100.0)
        XCTAssertEqual(viewModel.totalPnL, -300.0)
    }
    
    // MARK: - Helper Methods
    
    private func createSampleHoldings() -> [Holding] {
        return [
            Holding(symbol: "MAHABANK", quantity: 990, ltp: 38.05, avgPrice: 35, close: 40),
            Holding(symbol: "ICICI", quantity: 100, ltp: 118.25, avgPrice: 118.25, close: 118.25)
        ]
    }
}

class MockHoldingsRepository: HoldingsRepositoryProtocol {
    var mockResult: Result<[Holding], Error>?
    
    func fetchHoldings(completion: @escaping (Result<[Holding], Error>) -> Void) {
        if let result = mockResult {
            completion(result)
        }
    }
}

class MockHoldingsViewModelDelegate: HoldingsViewModelDelegate {
    var didLoadSuccessfully = false
    var didFail = false
    var receivedError: Error?
    var successExpectation: XCTestExpectation?
    var failureExpectation: XCTestExpectation?
    
    func didLoadHoldingsSuccessfully() {
        didLoadSuccessfully = true
        successExpectation?.fulfill()
    }
    
    func didFailToLoadHoldings(error: Error) {
        didFail = true
        receivedError = error
        failureExpectation?.fulfill()
    }
}

