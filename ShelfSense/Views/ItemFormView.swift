//
//  SwiftUIView.swift
//  ShelfSense
//
//  Created by Raul Dozal on 7/18/26.
//

import SwiftUI
import SwiftData
import PhotosUI
import UIKit

struct ItemFormView: View {
    @Bindable var item: FoodItem
    
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var photoErrorMessage = ""
    @State private var isShowingPhotoError = false
    
    var body: some View {
        Form {
            Section("Item") {
                TextField(
                    "Item name (max 40 characters)",
                    text: $item.name
                )
                .onChange(of: item.name) { _, newValue in
                    item.name = String(newValue.prefix(40))
                }

                TextField(
                    "Icon (max 2 characters)",
                    text: $item.icon
                )
                .onChange(of: item.icon) { _, newValue in
                    item.icon = String(newValue.prefix(2))
                }

                Stepper(
                    "Quantity: \(item.quantity)",
                    value: $item.quantity,
                    in: 1...100
                )
            }
            
            Section("Photo") {
                if let imageData = item.imageData,
                   let image = UIImage(data: imageData) {

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 100, height: 100)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )
                        .clipped()
                }

                PhotosPicker(
                    selection: $selectedPhotoItem,
                    matching: .images
                ) {
                    Label(
                        item.imageData == nil
                            ? "Choose Photo"
                            : "Change Photo",
                        systemImage: "photo"
                    )
                }

                if item.imageData != nil {
                    Button(
                        "Remove Photo",
                        role: .destructive
                    ) {
                        item.imageData = nil
                        selectedPhotoItem = nil
                    }
                }
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                guard let newItem else {
                    return
                }

                Task {
                    await loadImageFromPhotoItem(newItem)
                }
            }
            .alert(
                "Photo Error",
                isPresented: $isShowingPhotoError
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(photoErrorMessage)
            }

            Section("Storage Location") {
                Picker(
                    "Location",
                    selection: $item.storageLocation
                ) {
                    ForEach(
                        StorageLocation.allCases,
                        id: \.self
                    ) { location in
                        Text(location.title)
                            .tag(location)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Dates") {
                Toggle(
                    "Has Best-By Date",
                    isOn: $item.isBestBy
                )

                if item.isBestBy {
                    DatePicker(
                        "Best By",
                        selection: $item.bestBy,
                        displayedComponents: .date
                    )
                }

                Toggle(
                    "Has Expiration Date",
                    isOn: $item.isExpirationDate
                )

                if item.isExpirationDate {
                    DatePicker(
                        "Expiration Date",
                        selection: $item.expirationDate,
                        displayedComponents: .date
                    )
                }
            }
        }
    }
    
    @MainActor
    private func loadImageFromPhotoItem(_ photoItem: PhotosPickerItem) async {
        do {
            guard let data = try await photoItem.loadTransferable(
                type: Data.self
            ),
            let image = UIImage(data: data) else {
                photoErrorMessage =
                    "Could not load the selected image!"

                isShowingPhotoError = true
                return
            }

            saveSelectedImage(image)
        } catch {
            photoErrorMessage =
                "Could not read the selected image!"

            isShowingPhotoError = true
        }
    }
    
    @MainActor
    private func saveSelectedImage(_ image: UIImage) {
        guard let imageData = image.jpegData(compressionQuality: 0.75) else {
            photoErrorMessage = "Could not prepare the selected image!"
            isShowingPhotoError = true
            return
        }

        item.imageData = imageData
    }
}

#Preview {
    ItemFormView(item: FoodItem())
}
