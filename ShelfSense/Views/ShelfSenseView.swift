//
//  ShelfSenseScreen.swift
//  ShelfSense
//
//  Created by Raul Dozal on 7/11/26.
//

import SwiftUI
import SwiftData

struct ShelfSenseView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \FoodItem.timestamp)
    private var foodItems: [FoodItem]

    @StateObject private var viewModel = ShelfSenseViewModel()

    @State private var isShowingCustomAdd = false

    // Everything begins closed.
    @State private var visibleLocations: Set<StorageLocation> = []

    private var pantryItems: [FoodItem] {
        viewModel.pantryItems(from: foodItems)
    }

    private var refrigeratorItems: [FoodItem] {
        viewModel.refrigeratorItems(from: foodItems)
    }

    private var freezerItems: [FoodItem] {
        viewModel.freezerItems(from: foodItems)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                VStack(spacing: 14) {
                    instructionsView

                    storageControls

                    if visibleLocations.isEmpty {
                        closedStorageView
                    } else {
                        openStorageViews
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("ShelfSense")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    addItemMenu
                }
            }
            .sheet(item: $viewModel.selectedDetails) { item in
                ItemDetailView(item: item)
            }
            .sheet(isPresented: $isShowingCustomAdd) {
                ItemAddView()
            }
        }
    }

    private var instructionsView: some View {
        Text(
            visibleLocations.isEmpty
                ? "Choose a storage area below to view your items."
                : "Drag items between open storage areas. Double tap for details. Long press to delete."
        )
        .font(.system(size: 14, weight: .bold))
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
        .padding(.horizontal)
        .animation(
            .easeInOut,
            value: visibleLocations.isEmpty
        )
    }

    private var storageControls: some View {
        HStack(spacing: 10) {
            ForEach(
                StorageLocation.allCases,
                id: \.self
            ) { location in
                storageControlButton(for: location)
            }
        }
        .padding(.horizontal)
    }

    private func storageControlButton(for location: StorageLocation) -> some View {
        let isVisible = visibleLocations.contains(location)

        return Button {
            toggleStorage(location)
        } label: {
            VStack(spacing: 6) {
                Image(systemName: location.symbol)
                    .font(.title3)
                    .symbolEffect(
                        .bounce,
                        value: isVisible
                    )

                Text(location.title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                HStack(spacing: 4) {
                    Circle()
                        .fill(isVisible ? Color.green : Color.gray)
                        .frame(width: 7, height: 7)

                    Text(isVisible ? "Open" : "Closed")
                        .font(.caption2)
                }
            }
            .foregroundStyle(isVisible ? Color.primary : Color.secondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background {
                RoundedRectangle(cornerRadius: 14)
                    .fill(isVisible ? location.color : Color.gray.opacity(0.12))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        isVisible
                            ? location.color.opacity(0.9) : Color.gray.opacity(0.25),
                        lineWidth: isVisible ? 2 : 1
                    )
            }
            .shadow(
                color: isVisible ? location.color.opacity(0.45) : .clear,
                radius: isVisible ? 8 : 0
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(isVisible ? "Close" : "Open") \(location.title)")
    }

    private func toggleStorage(_ location: StorageLocation) {
        withAnimation(.snappy) {
            if visibleLocations.contains(location) {
                visibleLocations.remove(location)
            } else {
                visibleLocations.insert(location)
            }
        }
    }

    private var closedStorageView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "lock.fill")
                .font(.system(size: 90))
                .foregroundStyle(.secondary)
                .symbolRenderingMode(.hierarchical)

            VStack(spacing: 10) {
                Text("Storage Closed")
                    .font(.title2)
                    .fontWeight(.bold)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var openStorageViews: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: 12) {
                ForEach(StorageLocation.allCases, id: \.self) { location in
                    if visibleLocations.contains(location) {
                        storageView(
                            location: location,
                            items: items(for: location)
                        )
                        .transition(
                            .opacity.combined(
                                with: .scale
                            )
                        )
                    }
                }
            }
            .padding(.horizontal)
        }
        .scrollClipDisabled()
    }

    private func items(for location: StorageLocation) -> [FoodItem] {
        switch location {
        case .pantry:
            return pantryItems

        case .refrigerator:
            return refrigeratorItems

        case .freezer:
            return freezerItems
        }
    }

    @ViewBuilder
    private func storageView(
        location: StorageLocation,
        items: [FoodItem]
    ) -> some View {
        ItemStorageView(
            title: location.title,
            items: items,
            color: location.color,
            onSelect: viewModel.selectItem,
            onShowDetails: viewModel.showDetails,
            onMove: viewModel.moveCurrentItem,
            onDelete: { item in
                viewModel.deleteItem(
                    item,
                    using: modelContext
                )
            }
        )
        .zIndex( // This is currently not working since the ScrollView in ItemStorage is clipping view
            viewModel.currentItem?.storageLocation == location ? 1 : 0
        )
    }

    private var addItemMenu: some View {
        Menu {
            Button {
                viewModel.addItem(
                    using: modelContext
                )
            } label: {
                Label(
                    "Quick Add",
                    systemImage: "bolt.fill"
                )
            }

            Button {
                isShowingCustomAdd = true
            } label: {
                Label(
                    "Custom Add",
                    systemImage: "square.and.pencil"
                )
            }
        } label: {
            Image(systemName: "plus")
        }
    }
}

#Preview {
    ShelfSenseView()
        .modelContainer(
            for: FoodItem.self,
            inMemory: true
        )
}
