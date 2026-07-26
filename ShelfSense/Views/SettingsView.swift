//
//  Settings.swift
//  ShelfSense
//
//  Created by Raul Dozal on 7/11/26.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var foodItems: [FoodItem]

    @AppStorage("isDarkMode") private var isDarkMode = false

    @State private var locationToClear: StorageLocation?
    @State private var isShowingClearLocationAlert = false
    @State private var isShowingClearAllAlert = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Toggle(
                        "Dark Mode",
                        isOn: $isDarkMode
                    )
                }

                Section {
                    clearLocationButton(
                        location: .pantry,
                        systemImage: "cabinet.fill"
                    )

                    clearLocationButton(
                        location: .refrigerator,
                        systemImage: "refrigerator.fill"
                    )

                    clearLocationButton(
                        location: .freezer,
                        systemImage: "snowflake"
                    )
                } header: {
                    Text("Clear Storage")
                } footer: {
                    Text(
                        "Clearing a location permanently deletes every item stored there."
                    )
                }

                Section {
                    Button(
                        role: .destructive
                    ) {
                        isShowingClearAllAlert = true
                    } label: {
                        Label(
                            "Clear All Items",
                            systemImage: "trash.fill"
                        )
                    }
                    .disabled(foodItems.isEmpty)
                } header: {
                    Text("All ShelfSense Data")
                }
            }
            .navigationTitle("Settings")
            .alert(
                "Clear Storage Location?",
                isPresented: $isShowingClearLocationAlert
            ) {
                Button(
                    "Cancel",
                    role: .cancel
                ) {
                    locationToClear = nil
                }

                Button(
                    "Clear",
                    role: .destructive
                ) {
                    clearSelectedLocation()
                }
            } message: {
                if let locationToClear {
                    Text(
                        "This will permanently delete every item in \(locationToClear.title)."
                    )
                }
            }
            .alert(
                "Clear All Items?",
                isPresented: $isShowingClearAllAlert
            ) {
                Button(
                    "Cancel",
                    role: .cancel
                ) {
                }

                Button(
                    "Clear All",
                    role: .destructive
                ) {
                    clearAllItems()
                }
            } message: {
                Text(
                    "This will permanently delete all Pantry, Refrigerator, and Freezer items."
                )
            }
        }
    }

    @ViewBuilder
    private func clearLocationButton(
        location: StorageLocation,
        systemImage: String
    ) -> some View {
        Button(
            role: .destructive
        ) {
            locationToClear = location
            isShowingClearLocationAlert = true
        } label: {
            HStack {
                Label(
                    "Clear \(location.title)",
                    systemImage: systemImage
                )

                Spacer()

                Text("\(itemCount(for: location))")
                    .foregroundStyle(.secondary)
            }
        }
        .disabled(itemCount(for: location) == 0)
    }

    private func itemCount(for location: StorageLocation) -> Int {
        foodItems.filter {
            $0.storageLocation == location
        }
        .count
    }

    private func clearSelectedLocation() {
        guard let locationToClear else {
            return
        }

        let itemsToDelete = foodItems.filter {
            $0.storageLocation == locationToClear
        }

        for item in itemsToDelete {
            modelContext.delete(item)
        }

        saveChanges()
        self.locationToClear = nil
    }

    private func clearAllItems() {
        for item in foodItems {
            modelContext.delete(item)
        }

        saveChanges()
    }

    private func saveChanges() {
        do {
            try modelContext.save()
        } catch {
            print("Could not save changes: \(error)")
        }
    }
}

#Preview {
    SettingsView()
        .modelContainer(
            for: FoodItem.self,
            inMemory: true
        )
}
