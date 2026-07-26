//
//  ExpiringItemRowView.swift
//  ShelfSense
//
//  Created by Raul Dozal on 7/18/26.
//

import SwiftUI

struct ExpiringItemRowView: View {
    let item: FoodItem

    var body: some View {
        HStack(spacing: 14) {
            Group {
                if let imageData = item.imageData,
                   let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                } else {
                    Text(item.icon)
                        .font(.system(size: 36))
                }
            }
            .frame(width: 46, height: 46)
            .background(.thinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .clipped()

            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.headline)

                Text(item.storageLocation.title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                // Determine if the date is Best By or Expiration Date
                if let date = item.relevantExpirationDate {
                    Text(dateMessage(for: date))
                        .font(.caption)
                        .foregroundStyle(
                            date < Calendar.current.startOfDay(for: Date())
                                ? .red
                                : .secondary
                        )
                }
            }

            Spacer()

            Text("x\(item.quantity)")
                .font(.subheadline)
                .fontWeight(.semibold)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(.thinMaterial)
                .clipShape(Capsule())
        }
        .padding(.vertical, 4)
    }

    private func dateMessage(for date: Date) -> String {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let itemDate = calendar.startOfDay(for: date)

        let numberOfDays = calendar.dateComponents(
            [.day],
            from: today,
            to: itemDate
        ).day ?? 0

        if numberOfDays < 0 {
            let daysExpired = abs(numberOfDays)

            return daysExpired == 1
                ? "Expired yesterday"
                : "Expired \(daysExpired) days ago"
        }

        if numberOfDays == 0 {
            return "\(item.expirationTitle): Today"
        }

        if numberOfDays == 1 {
            return "\(item.expirationTitle): Tomorrow"
        }

        let formattedDate = date.formatted(
            date: .abbreviated,
            time: .omitted
        )

        return "\(item.expirationTitle): \(formattedDate)"
    }
}

#Preview {
    ExpiringItemRowView(item: FoodItem())
}
