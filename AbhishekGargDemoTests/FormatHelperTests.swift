//
//  FormatHelperTests.swift
//  AbhishekGargDemoTests
//
//  Created by Abhishek Garg on 11/13/25.
//

import XCTest
@testable import AbhishekGargDemo

final class FormatHelperTests: XCTestCase {
    
    // MARK: - Format Tests
    
    func testFormat_WithDecimal() {
        let result = FormatHelper.format(1234.56)
        XCTAssertEqual(result, "1,234.56")
    }
    
    func testFormat_WithLargeNumber() {
        let result = FormatHelper.format(1234567.89)
        XCTAssertEqual(result, "12,34,567.89")
    }
    
    func testFormat_WithNegativeNumber() {
        let result = FormatHelper.format(-1234.56)
        XCTAssertEqual(result, "-1,234.56")
    }
    
    func testFormat_WithManyDecimals() {
        let result = FormatHelper.format(123.456789)
        XCTAssertEqual(result, "123.46") // Should round to 2 decimals
    }
    
    // MARK: - Double Extension Tests
    
    func testSignedParts_WithPositiveValue() {
        let result = 1234.56.signedParts()
        
        XCTAssertEqual(result.prefix, "₹ ")
        XCTAssertEqual(result.absValue, "1,234.56")
        XCTAssertEqual(result.color, .systemGreen)
    }
    
    func testSignedParts_WithNegativeValue() {
        let result = (-1234.56).signedParts()
        
        XCTAssertEqual(result.prefix, "-₹ ")
        XCTAssertEqual(result.absValue, "1,234.56")
        XCTAssertEqual(result.color, .systemRed)
    }
}

