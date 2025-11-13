//
//  CoreDataStack.swift
//  AbhishekGargDemo
//
//  Created by Abhishek Garg on 11/12/25.
//

import Foundation
import CoreData

final class CoreDataStack {
    static let shared = CoreDataStack()

    let container: NSPersistentContainer

    private init() {
        container = NSPersistentContainer(name: "AbhishekGargDemo")
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Core Data load error: \(error)")
            }
        }
    }

    var context: NSManagedObjectContext { container.viewContext }

    func saveContext() {
        let context = container.viewContext
        if context.hasChanges {
            do {
                try context.save()
                print("Core Data saved successfully")
            } catch {
                print("Failed to save context: \(error)")
            }
        }
    }
}
