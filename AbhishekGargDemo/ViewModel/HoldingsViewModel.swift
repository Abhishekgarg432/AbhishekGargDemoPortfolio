//
//  HoldingsViewModel.swift
//  AbhishekGargDemo
//
//  Created by Abhishek Garg on 11/12/25.
//

import Foundation

protocol HoldingsViewModelDelegate: AnyObject {
    func didLoadHoldingsSuccessfully()
    func didFailToLoadHoldings(error: Error)
}

final class HoldingsViewModel {
    
    weak var delegate: HoldingsViewModelDelegate?
    private let repository: HoldingsRepositoryProtocol
    var holdings: [Holding] = []
    
    // MARK: - Computed Properties
    var totalInvestment: Double {
        holdings.reduce(0) { $0 + ($1.avgPrice * $1.quantity) }
    }
    
    var currentValue: Double {
        holdings.reduce(0) { $0 + ($1.ltp * $1.quantity) }
    }
    
    var totalPnL: Double {
        currentValue - totalInvestment
    }
    
    var todaysPnL: Double {
        // Today's P&L = (Close - LTP) * Quantity for each holding
        holdings.reduce(0) { $0 + (($1.close - $1.ltp) * $1.quantity) }
    }
    
    init(repository: HoldingsRepositoryProtocol) {
        self.repository = repository
    }
    
    func fetchData() {        
        repository.fetchHoldings { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                switch result {
                case .success(let holdings):
                    self.holdings = holdings
                    self.delegate?.didLoadHoldingsSuccessfully()
                case .failure(let error):
                    self.holdings = []
                    self.delegate?.didFailToLoadHoldings(error: error)
                }
            }
        }
    }
}

