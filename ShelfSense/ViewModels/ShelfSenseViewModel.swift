//
//  ShelfSenseViewModel.swift
//  ShelfSense
//
//  Created by Raul Dozal on 7/12/26.
//

import Foundation
import SwiftData
import SwiftUI
import Combine

@MainActor
final class ShelfSenseViewModel: ObservableObject {
    @Published var currentItem: FoodItem?
    @Published var selectedDetails: FoodItem?

    func pantryItems(from foodItems: [FoodItem]) -> [FoodItem] {
        foodItems.filter {
            $0.storageLocation == .pantry
        }
    }

    func refrigeratorItems(from foodItems: [FoodItem]) -> [FoodItem] {
        foodItems.filter {
            $0.storageLocation == .refrigerator
        }
    }

    func freezerItems(from foodItems: [FoodItem]) -> [FoodItem] {
        foodItems.filter {
            $0.storageLocation == .freezer
        }
    }

    func selectItem(_ item: FoodItem) {
        currentItem = item
    }

    func showDetails(_ item: FoodItem) {
        selectedDetails = item
    }

    func moveCurrentItem(direction: Int) {
        // Unwrap currentItem or if nil then return because nothing to move
        guard let currentItem else {
            return
        }
        
        // Even if location is closed any drag will treat in the same order of locations
        let locations = StorageLocation.allCases

        guard let currentLocationIndex = locations.firstIndex(
            of: currentItem.storageLocation
        ) else {
            return
        }
        
        let destinationIndex = currentLocationIndex + direction
        
        // Determine where did the destination location is
        guard locations.indices.contains(destinationIndex) else {
            return
        }

        withAnimation(.spring()) {
            currentItem.storageLocation = locations[destinationIndex]
        }
    }

    func addItem(using modelContext: ModelContext) {
        let newItem = FoodItem()

        modelContext.insert(newItem)
        currentItem = newItem

        save(using: modelContext)
    }

    func deleteItem(_ item: FoodItem, using modelContext: ModelContext) {
        // Are both variables pointing to the same object in memory
        if currentItem === item {
            currentItem = nil
        }
        
        // Are both variables pointing to the same object in memory
        if selectedDetails === item {
            selectedDetails = nil
        }

        modelContext.delete(item)
        save(using: modelContext)
    }

    func clearAllItems(_ foodItems: [FoodItem], using modelContext: ModelContext) {
        withAnimation(.easeOut(duration: 0.22)) {
            for item in foodItems {
                modelContext.delete(item)
            }

            currentItem = nil
            selectedDetails = nil
        }

        save(using: modelContext)
    }

    private func save(using modelContext: ModelContext) {
        do {
            try modelContext.save()
        } catch {
            print("Unable to save ShelfSense data: \(error)")
        }
    }
}
