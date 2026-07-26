//
//  ExpiringSoonView.swift
//  ShelfSense
//
//  Created by Raul Dozal on 7/18/26.
//

import SwiftUI
import SwiftData

struct ExpiringSoonView: View {
    // @Query to automatically fetch the database for the latest changes and update view automatically
    @Query private var foodItems: [FoodItem]

    private var datedItems: [FoodItem] {
        foodItems
            .filter { $0.relevantExpirationDate != nil }
            .sorted {
                guard
                    let firstDate = $0.relevantExpirationDate,
                    let secondDate = $1.relevantExpirationDate
                else {
                    return false
                }

                return firstDate < secondDate
            }
    }

    private var expiredItems: [FoodItem] {
        datedItems.filter { item in
            guard let date = item.relevantExpirationDate else {
                return false
            }

            return date < startOfToday
        }
    }

    private var expiringTodayItems: [FoodItem] {
        datedItems.filter { item in
            guard let date = item.relevantExpirationDate else {
                return false
            }

            return Calendar.current.isDateInToday(date)
        }
    }

    private var nextThreeDaysItems: [FoodItem] {
        datedItems.filter { item in
            guard let date = item.relevantExpirationDate else {
                return false
            }

            return date > endOfToday &&
                date <= dateAfter(days: 3)
        }
    }

    private var nextSevenDaysItems: [FoodItem] {
        datedItems.filter { item in
            guard let date = item.relevantExpirationDate else {
                return false
            }

            return date > dateAfter(days: 3) &&
                date <= dateAfter(days: 7)
        }
    }

    private var laterItems: [FoodItem] {
        datedItems.filter { item in
            guard let date = item.relevantExpirationDate else {
                return false
            }

            return date > dateAfter(days: 7)
        }
    }

    private var startOfToday: Date {
        Calendar.current.startOfDay(for: Date())
    }

    private var endOfToday: Date {
        Calendar.current.date(
            byAdding: .day,
            value: 1,
            to: startOfToday
        ) ?? Date()
    }

    var body: some View {
        NavigationStack {
            Group {
                if datedItems.isEmpty {
                    ContentUnavailableView(
                        "No Expiration Dates",
                        systemImage: "calendar.badge.checkmark",
                        description: Text(
                            "Items with a best-by or expiration date will appear here."
                        )
                    )
                } else {
                    List {
                        expirationSection(
                            title: "Expired",
                            items: expiredItems,
                            systemImage: "exclamationmark.triangle.fill"
                        )

                        expirationSection(
                            title: "Today",
                            items: expiringTodayItems,
                            systemImage: "calendar.circle.fill"
                        )

                        expirationSection(
                            title: "Next 3 Days",
                            items: nextThreeDaysItems,
                            systemImage: "clock.fill"
                        )

                        expirationSection(
                            title: "Next 7 Days",
                            items: nextSevenDaysItems,
                            systemImage: "calendar"
                        )

                        expirationSection(
                            title: "Later",
                            items: laterItems,
                            systemImage: "calendar.badge.plus"
                        )
                    }
                }
            }
            .navigationTitle("Expiring Soon")
        }
    }

    @ViewBuilder
    private func expirationSection(
        title: String,
        items: [FoodItem],
        systemImage: String
    ) -> some View {
        if !items.isEmpty {
            Section {
                ForEach(items) { item in
                    ExpiringItemRowView(item: item)
                }
            } header: {
                Label(title, systemImage: systemImage)
            }
        }
    }

    private func dateAfter(days: Int) -> Date {
        Calendar.current.date(
            byAdding: .day,
            value: days,
            to: endOfToday
        ) ?? Date()
    }
}

#Preview {
    ExpiringSoonView()
        .modelContainer(
            for: FoodItem.self,
            inMemory: true
        )
}
