//
//  ItemEdit.swift
//  ShelfSense
//
//  Created by Raul Dozal on 7/12/26.
//

import SwiftUI
import SwiftData

struct ItemEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let originalItem: FoodItem

    @State private var draftItem: FoodItem

    init(item: FoodItem) {
        originalItem = item

        _draftItem = State(
            initialValue: FoodItem(copying: item)
        )
    }

    var trimmedName: String {
        draftItem.name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
    }

    var body: some View {
        NavigationStack {
            ItemFormView(item: draftItem)
                .navigationTitle("Edit Item")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            dismiss()
                        }
                    }

                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            saveChanges()
                        }
                        .disabled(trimmedName.isEmpty)
                    }
                }
        }
    }

    private func saveChanges() {
        draftItem.name = trimmedName
        originalItem.copyValues(from: draftItem)

        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Could not save item changes: \(error)")
        }
    }
}

#Preview {
    ItemEditView(item: FoodItem())
    .modelContainer(
        for: FoodItem.self,
        inMemory: true
    )
}
