//
//  ItemStorage.swift
//  ShelfSense
//
//  Created by Raul Dozal on 7/11/26.
//

import SwiftUI

struct ItemStorageView: View {
    let title: String
    let items: [FoodItem]
    let color: Color
    let onSelect: (FoodItem) -> Void
    let onShowDetails: (FoodItem) -> Void
    let onMove: (Int) -> Void
    let onDelete: (FoodItem) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title.uppercased())
                .font(.system(size: 13, weight: .bold))
                .tracking(2.2)
                .foregroundStyle(.black)
            
            if items.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "shippingbox")
                        .font(.system(size: 25))
                    Text("No items here")
                        .font(.system(size: 13, weight: .bold))
                }
                .foregroundStyle(.black.opacity(0.5))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 30)
            } else {
                ScrollView{
                    LazyVStack(spacing: 12) {
                        ForEach(items) { item in
                            ItemView(
                                item: item,
                                onSelect: onSelect,
                                onShowDetails: onShowDetails,
                                onMove: onMove,
                                onDelete: onDelete
                            )
                        }
                    }
                    .padding(.bottom, 8)
                }
                .scrollIndicators(.visible)

                HStack(spacing: 6) {
                        Text("Swipe to navigate")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(.thinMaterial)
                    .clipShape(Capsule())
                    
            }
        }
        .padding(10)
        .frame(width: 180)
        .frame(minHeight: 420)
        .background {
            RoundedRectangle(cornerRadius: 20)
                .fill(color)
        }
    }
}

#Preview {
ItemStorageView(title: "Refrigerator", items: [FoodItem()], color: .blue, onSelect: { _ in }, onShowDetails: { _ in }, onMove: { _ in }, onDelete: { _ in })
}
