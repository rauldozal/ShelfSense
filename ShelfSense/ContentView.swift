//
//  ContentView.swift
//  ShelfSense
//
//  Created by Raul Dozal on 6/28/26.
//

import SwiftUI
import SwiftData

enum TabSelection {
    case home
    case expiringSoon
    case settings
}

struct ContentView: View {
    @State private var selection: TabSelection = .home
    @AppStorage("isDarkMode") private var isDarkMode = false

    var body: some View {
        TabView(selection: $selection) {
            Tab(
                "Home",
                systemImage: "house.fill",
                value: .home
            ) {
                ShelfSenseView()
            }

            Tab(
                "Expiring",
                systemImage: "calendar.badge.clock",
                value: .expiringSoon
            ) {
                ExpiringSoonView()
            }

            Tab(
                "Settings",
                systemImage: "gearshape.fill",
                value: .settings
            ) {
                SettingsView()
            }
        }
        .preferredColorScheme(
            isDarkMode ? .dark : .light
        )
    }
}

#Preview {
    ContentView()
        .modelContainer(
            for: FoodItem.self,
            inMemory: true
        )
}
