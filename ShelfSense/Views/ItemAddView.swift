//
//  ItemAddView.swift
//  ShelfSense
//
//  Created by Raul Dozal on 7/18/26.
//

import SwiftUI
import SwiftData

struct ItemAddView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var draftItem: FoodItem = FoodItem(name: "", icon: "")

    var trimmedName: String {
        draftItem.name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
    }

    var body: some View {
        NavigationStack {
            ItemFormView(item: draftItem)
                .navigationTitle("Add Item")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            dismiss()
                        }
                    }

                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            addItem()
                        }
                        .disabled(trimmedName.isEmpty)
                    }
                }
        }
    }

    private func addItem() {
        draftItem.name = trimmedName

        modelContext.insert(draftItem)

        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Could not add item: \(error)")
        }
    }
}

#Preview {
    ItemAddView()
        .modelContainer(
            for: FoodItem.self,
            inMemory: true
        )
}
