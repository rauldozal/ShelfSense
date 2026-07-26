//
//  Item.swift
//  ShelfSense
//
//  Created by Raul Dozal on 6/28/26.
//

import Foundation
import SwiftData
import SwiftUI

enum StorageLocation: String, Codable, CaseIterable {
    case pantry
    case refrigerator
    case freezer

    var title: String {
        switch self {
        case .pantry:
            return "Pantry"
        case .refrigerator:
            return "Refrigerator"
        case .freezer:
            return "Freezer"
        }
    }
    
    var color: Color {
        switch self {
        case .pantry:
            return Color(
                red: 0.92,
                green: 0.82,
                blue: 0.65
            )
        case .refrigerator:
            return Color(
                red: 0.82,
                green: 0.94,
                blue: 0.80
            )
        case .freezer:
            return Color(
                red: 0.70,
                green: 0.88,
                blue: 1.0
            )
        }
    }

    var symbol: String {
        switch self {
        case .pantry:
            return "cabinet"
        case .refrigerator:
            return "refrigerator"
        case .freezer:
            return "snowflake"
        }
    }
}

@Model
final class FoodItem {
    var name: String
    var icon: String
    @Attribute(.externalStorage)
    var imageData: Data?
    var isBestBy: Bool
    var bestBy: Date
    var isExpirationDate: Bool
    var expirationDate: Date
    var quantity: Int
    var storageLocation: StorageLocation
    var timestamp: Date
    
    init(
        name: String = "Apple",
        icon: String = "🍎",
        imageData: Data? = nil,
        quantity: Int = 1,
        storageLocation: StorageLocation = .refrigerator,
        isBestBy: Bool = false,
        bestBy: Date = Date(),
        isExpirationDate: Bool = false,
        expirationDate: Date = Date(),
        timestamp: Date = Date()
    ) {
        self.name = name
        self.icon = icon
        self.imageData = imageData
        self.quantity = quantity
        self.storageLocation = storageLocation
        self.isBestBy = isBestBy
        self.bestBy = bestBy
        self.isExpirationDate = isExpirationDate
        self.expirationDate = expirationDate
        self.timestamp = timestamp
    }
    
    // Allows to easily create a copy of a specific FoodItem instance
    convenience init(copying item: FoodItem) {
        self.init(
            name: item.name,
            icon: item.icon,
            imageData: item.imageData,
            quantity: item.quantity,
            storageLocation: item.storageLocation,
            isBestBy: item.isBestBy,
            bestBy: item.bestBy,
            isExpirationDate: item.isExpirationDate,
            expirationDate: item.expirationDate
        )
    }

    func copyValues(from item: FoodItem) {
        name = item.name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        icon = item.icon
        imageData = item.imageData
        
        quantity = item.quantity
        storageLocation = item.storageLocation

        isBestBy = item.isBestBy
        bestBy = item.bestBy

        isExpirationDate = item.isExpirationDate
        expirationDate = item.expirationDate
    }
}

extension FoodItem {
    var relevantExpirationDate: Date? {
        let dates = [
            isBestBy ? bestBy : nil,
            isExpirationDate ? expirationDate : nil
        ]
        .compactMap { $0 } // removes nil values

        return dates.min()
    }

    var expirationTitle: String {
        if isExpirationDate &&
            relevantExpirationDate == expirationDate {
            return "Expiration Date"
        }

        if isBestBy &&
            relevantExpirationDate == bestBy {
            return "Best By"
        }

        return "Date"
    }
}
