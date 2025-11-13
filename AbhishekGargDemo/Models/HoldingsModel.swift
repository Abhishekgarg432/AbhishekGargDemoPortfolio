//
//  HoldingsModel.swift
//  AbhishekGargDemo
//
//  Created by Abhishek Garg on 11/12/25.
//

import Foundation

struct HoldingsResponse: Codable {
    let data: HoldingsData
}

struct HoldingsData: Codable {
    let userHolding: [Holding]
}

struct Holding: Codable {
    let symbol: String
    let quantity: Double
    let ltp: Double
    let avgPrice: Double
    let close: Double
}
