//
//  AppConstants.swift
//  AbhishekGargDemo
//
//  Created by Abhishek Garg on 11/13/25.
//

import UIKit

enum AppConstants {
    
    // MARK: - Animation
    enum Animation {
        static let defaultDuration: TimeInterval = 0.3
        static let springDamping: CGFloat = 0.8
        static let springVelocity: CGFloat = 0.5
    }
    
    // MARK: - UI
    enum UI {
        static let defaultDetailsViewHeight: CGFloat = 122.0
    }
    
    // MARK: - Cell Identifiers
    enum CellIdentifier {
        static let holdingCell = "HoldingTableViewCell"
    }
    
    // MARK: - Error Messages
    enum ErrorMessage {
        static let networkError = "Unable to fetch data. Please check your connection."
        static let offlineNoCache = "No cached data available. Please connect to the internet."
        static let decodingError = "Failed to parse data. Please try again."
    }
}

