//
//  HoldingsStore.swift
//  AbhishekGargDemo
//
//  Created by Abhishek Garg on 11/12/25.
//

import CoreData
import Foundation

final class HoldingsStore {
    private let context = CoreDataStack.shared.context

    func saveHoldings(_ holdings: [Holding]) {
        deleteAllHoldings() // remove old cache before saving new data

        for item in holdings {
            let entity = Holdings(context: context)
            entity.symbol = item.symbol
            entity.quantity = item.quantity
            entity.ltp = item.ltp
            entity.avgPrice = item.avgPrice
            entity.close = item.close
        }

        CoreDataStack.shared.saveContext()
    }

    func fetchHoldings() -> [Holding] {
        let request: NSFetchRequest<Holdings> = Holdings.fetchRequest()
        do {
            let result = try context.fetch(request)
            return result.map {
                Holding(
                    symbol: $0.symbol ?? "",
                    quantity: $0.quantity,
                    ltp: $0.ltp,
                    avgPrice: $0.avgPrice,
                    close: $0.close
                )
            }
        } catch {
            print("Fetch error: \(error)")
            return []
        }
    }

    func deleteAllHoldings() {
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = Holdings.fetchRequest()
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        do {
            try context.execute(deleteRequest)
        } catch {
            print("Delete error: \(error)")
        }
    }
}
