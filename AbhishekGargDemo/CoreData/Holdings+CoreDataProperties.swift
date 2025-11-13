//
//  Holdings+CoreDataProperties.swift
//  AbhishekGargDemo
//
//  Created by Abhishek Garg on 11/12/25.
//
//

import Foundation
import CoreData


extension Holdings {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Holdings> {
        return NSFetchRequest<Holdings>(entityName: "Holdings")
    }

    @NSManaged public var symbol: String?
    @NSManaged public var quantity: Double
    @NSManaged public var ltp: Double
    @NSManaged public var avgPrice: Double
    @NSManaged public var close: Double

}

extension Holdings : Identifiable {

}
