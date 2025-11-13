//
//  HoldingsRepository.swift
//  AbhishekGargDemo
//
//  Created by Abhishek Garg on 11/12/25.
//

import Foundation
import Network

protocol HoldingsRepositoryProtocol {
    func fetchHoldings(completion: @escaping (Result<[Holding], Error>) -> Void)
}

final class HoldingsRepository: HoldingsRepositoryProtocol {
    private let service = HoldingsService()
    private let coreData = HoldingsStore()
    private let monitor = NWPathMonitor()
    private var isOnline = true

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            self?.isOnline = (path.status == .satisfied)
        }
        monitor.start(queue: DispatchQueue(label: "NetworkMonitor"))
    }

    func fetchHoldings(completion: @escaping (Result<[Holding], Error>) -> Void) {
        if isOnline {
            service.fetchHoldings { [weak self] result in
                switch result {
                case .success(let holdings):
                    self?.coreData.saveHoldings(holdings)
                    completion(.success(holdings))
                case .failure(let error):
                    // Fallback to cached data
                    if let cached = self?.coreData.fetchHoldings(), !cached.isEmpty {
                        completion(.success(cached))
                    } else {
                        completion(.failure(error))
                    }
                }
            }
        } else {
            // Offline mode
            let cached = coreData.fetchHoldings()
            if !cached.isEmpty {
                completion(.success(cached))
            } else {
                completion(.failure(NSError(domain: "Offline_NoCache", code: -1)))
            }
        }
    }
}
