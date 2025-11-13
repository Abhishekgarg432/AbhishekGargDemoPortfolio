//
//  UIHelpers.swift
//  AbhishekGargDemo
//
//  Created by Abhishek Garg on 11/13/25.
//

import Foundation
import UIKit

final class FormatHelper {

    static let twoDecimalFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = 2
        f.minimumFractionDigits = 2
        f.groupingSeparator = ","
        f.usesGroupingSeparator = true
        return f
    }()

    static func format(_ value: Double) -> String {
        return twoDecimalFormatter.string(from: NSNumber(value: value))
        ?? String(format: "%.2f", value)
    }
}

extension Double {
    /// e.g. (prefix: "₹ ", absValue: "1,234.56", color: green/red)
    func signedParts() -> (prefix: String, absValue: String, color: UIColor) {
        let formatter = FormatHelper.twoDecimalFormatter

        let isPositive = (self >= 0)
        let prefix = isPositive ? "₹ " : "-₹ "
        let color: UIColor = isPositive ? .systemGreen : .systemRed
        let absText = formatter.string(from: NSNumber(value: abs(self)))
        ?? String(format: "%.2f", abs(self))

        return (prefix, absText, color)
    }
}
