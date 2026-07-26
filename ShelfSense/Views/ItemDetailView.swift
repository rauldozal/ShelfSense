//
//  FoodDetail.swift
//  ShelfSense
//
//  Created by Raul Dozal on 7/11/26.
//

import SwiftUI

struct ItemDetailView: View {
    @Environment(\.dismiss) private var dismiss
    
    let item: FoodItem
    
    @State private var isShowingEditView = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if let imageData = item.imageData,
                   let uiImage = UIImage(data: imageData) {

                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 140, height: 140)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 20)
                        )
                        .clipped()
                } else {
                    Text(item.icon)
                        .font(.system(size: 80))
                }
                
                Text(item.name)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.black)

                VStack(alignment: .leading, spacing: 24) {
                    DetailRowView(
                        label: "Quantity",
                        value: "\(item.quantity)"
                    )

                    DetailRowView(
                        label: "Location",
                        value: item.storageLocation.title
                    )

                    if item.isBestBy {
                        DetailRowView(
                            label: "Best By",
                            value: item.bestBy.formatted(
                                date: .abbreviated,
                                time: .omitted
                            )
                        )
                    }

                    if item.isExpirationDate {
                        DetailRowView(
                            label: "Expiration",
                            value: item.expirationDate.formatted(
                                date: .abbreviated,
                                time: .omitted
                            )
                        )
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(
                    Color(
                        red: 0.95,
                        green: 0.95,
                        blue: 0.97
                    )
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 18)
                )

                Spacer()
            }
            .padding()
            .navigationTitle("Item Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Edit") {
                        isShowingEditView = true
                    }
                }
            }
            .sheet(isPresented: $isShowingEditView) {
                ItemEditView(item: item)
            }
        }
    }
}

struct DetailRowView: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label.uppercased())
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.gray)

            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.black)
        }
    }
}

#Preview {
    ItemDetailView(item: FoodItem())
}
