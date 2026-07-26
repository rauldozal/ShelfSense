//
//  ShelfSenseApp.swift
//  ShelfSense
//
//  Created by Raul Dozal on 6/28/26.
//

import SwiftUI
import SwiftData

@main
struct ShelfSenseApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            FoodItem.self
        ])

        let isRunningPreview =
            ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"

        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: isRunningPreview // True: Stored in RAM only; False: Stored in disk
        )

        do {
            return try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
