//
//  ItemView.swift
//  ShelfSense
//
//  Created by Raul Dozal on 7/11/26.
//

import SwiftUI

struct ItemView: View {
    let item: FoodItem
    let onSelect: (FoodItem) -> Void
    let onShowDetails: (FoodItem) -> Void
    let onMove: (Int) -> Void
    let onDelete: (FoodItem) -> Void

    // stores how far the item has moved while the user drags it. Height and width movement
    @State private var itemOffset: CGSize = .zero
    // stops the user from tapping or dragging again while the item is leaving the storage space
    @State private var isAnimatingOut = false
    @State private var isShowingDeleteAlert = false
    @State private var isHorizontalDragging = false
    
    let dragThreshold: CGFloat = 70

    var body: some View {
        HStack {
            if let imageData = item.imageData,
               let uiImage = UIImage(data: imageData) {

                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 44, height: 44)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 8)
                    )
                    .clipped()
            } else {
                Text(item.icon)
                    .font(.system(size: 40))
                    .frame(width: 44, height: 44)
            }

            VStack(alignment: .leading) {
                Text(item.name)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.primary)

                Text("Quantity: \(item.quantity)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .offset(itemOffset)
        .scaleEffect(itemOffset == .zero ? 1 : 1.05)
        .simultaneousGesture(dragGesture)
        .simultaneousGesture(tapGesture)
        .onLongPressGesture(minimumDuration: 0.7) {
            if !isAnimatingOut {
                onSelect(item)
                isShowingDeleteAlert = true
            }
        }
        .alert(
            "Delete \(item.name) from \(item.storageLocation.title)?",
            isPresented: $isShowingDeleteAlert
        ) {
            Button("Cancel", role: .cancel) { }

            Button("Delete", role: .destructive) {
                onDelete(item)
            }
        } message: {
            Text("This item will be permanently deleted.")
        }
    }

    private var tapGesture: some Gesture {
        TapGesture(count: 2)
            .exclusively(before: TapGesture(count: 1))
            .onEnded { result in
                switch result {
                case .first:
                    onSelect(item)
                    onShowDetails(item)

                case .second:
                    onSelect(item)
                }
            }
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard !isAnimatingOut else {
                    return
                }

                let horizontalDistance =
                    abs(value.translation.width)

                let verticalDistance =
                    abs(value.translation.height)

                // Ignore vertical swipes so the ScrollView can handle them.
                guard horizontalDistance > verticalDistance else {
                    return
                }

                isHorizontalDragging = true
                onSelect(item)

                itemOffset = CGSize(
                    width: value.translation.width,
                    height: 0
                )
            }
            .onEnded { value in
                guard !isAnimatingOut else {
                    return
                }

                let horizontalDistance =
                    abs(value.translation.width)

                let verticalDistance =
                    abs(value.translation.height)

                guard isHorizontalDragging,
                      horizontalDistance > verticalDistance else {
                    isHorizontalDragging = false
                    snapBack()
                    return
                }

                let distance = value.translation.width

                if abs(distance) > dragThreshold {
                    moveItem(horizontalDistance: distance)
                } else {
                    snapBack()
                }

                isHorizontalDragging = false
            }
    }
    
    private func moveItem(horizontalDistance: CGFloat) {
        let direction = horizontalDistance > 0 ? 1 : -1

        isAnimatingOut = true

        withAnimation(.easeOut(duration: 0.22)) {
            itemOffset = CGSize(
                width: direction > 0 ? 250 : -250,
                height: 0
            )
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            onSelect(item)
            onMove(direction)

            itemOffset = .zero
            isAnimatingOut = false
        }
    }

    private func snapBack() {
        withAnimation(.spring()) {
            itemOffset = .zero
        }
    }
}

#Preview {
    ItemView(item: FoodItem(), onSelect: { _ in }, onShowDetails: { _ in }, onMove: { _ in }, onDelete: { _ in })
}
